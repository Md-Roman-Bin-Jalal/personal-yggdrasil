<script lang="ts">
  import { onMount } from 'svelte';
  import { page } from '$app/stores';
  import { goto } from '$app/navigation';
  import { supabase } from '$lib/supabaseClient';
  import TreeScene from '../../components/TreeScene.svelte';
  import { facebookAuth } from '$lib/services/facebook';
  import { analyzeUserActivity } from '$lib/utils/activityAnalysis';
  import { getCurrentValue, calculateProgress, getGoalTypeLabel, type GoalType } from '$lib/utils/goalUtils';
  import { getAllFoundationMetrics, type FoundationMetrics, type FoundationType } from '$lib/utils/foundationUtils';
  import FoundationExplorer from '../../components/FoundationExplorer.svelte';
  import RealmJournal from '../../components/RealmJournal.svelte';
  import MilestonesPanel from '../../components/MilestonesPanel.svelte';
  import { getClaimableMilestones } from '$lib/utils/milestones';
  import type { RealmName } from '$lib/utils/realmEffects';

  let assignedModel: string | null = null;
  let loading = true;
  let error: string | null = null;
  
  // Activity Densities
  let socialDensity = 0;
  let productiveDensity = 0;
  let activityCount = 0;
  
  // Foundation Data
  let foundationMetrics: Record<string, FoundationMetrics> | null = null;
  let activeFoundation: FoundationMetrics | null = null;
  
  // Screenshot state
  let hideGoalLeavesForScreenshot = false;
  
  // Realm Journal state
  let showRealmJournal = false;
  let selectedRealmForJournal: RealmName | null = null;
  
  // Milestones & Runes state
  let showMilestonesPanel = false;
  let runePoints = 0;
  let claimedMilestones: Record<string, boolean> = {};
  let facebookData: any = null;
  let claimableCount = 0;
  
  // Goal data
  let userGoal: { goal_type: GoalType; target_value: number } | null = null;
  let currentValue = 0;
  let progress = 0;
  
  let targetUserId: string | null = null;
  let viewerId: string | null = null;
  let targetUserName: string | null = null;
  let isOwner = false;
  
  let selectedDate = ''; // YYYY-MM-DD
  
  // Reactively update params when URL changes
  $: {
      targetUserId = $page.url.searchParams.get('user');
      selectedDate = $page.url.searchParams.get('date') || '';
  }

  // Handle journal open from TreeScene
  function handleOpenJournal(event: CustomEvent<{ realm: RealmName }>) {
    if (!viewerId) return; // Only allow journaling if logged in
    selectedRealmForJournal = event.detail.realm;
    showRealmJournal = true;
  }

  // Trigger load when these change
  $: if (targetUserId || (viewerId && !targetUserId)) {
      // If no target, use viewer. If target, use target.
      const idToLoad = targetUserId || viewerId;
      if (idToLoad) {
          // If viewing self, check ownership flag
          if (idToLoad === viewerId) isOwner = true;
          else isOwner = false;
          
          loadGarden(idToLoad, selectedDate);
      }
  }

  onMount(async () => {
    // Subscribe to Auth
    // Subscribe to Auth
    const unsubscribe = facebookAuth.subscribe(async (state) => {
        if (state.isLoading) return;

        if (state.userData && state.userData.id) {
            viewerId = state.userData.id;
            
            console.log('Auth State Update:', { 
                owner: isOwner, 
                currentModel: assignedModel, 
                newModel: state.userData.assigned_model 
            });

            // If viewing own garden, allow real-time updates from the service (e.g. after model calculation)
            if (isOwner && state.userData.assigned_model && state.userData.assigned_model !== assignedModel) {
                 console.log('Received updated model from auth service:', state.userData.assigned_model);
                 assignedModel = state.userData.assigned_model;
                  // Ensure .glb extension if missing
                 if (assignedModel && !assignedModel.endsWith('.glb')) {
                     assignedModel += '.glb';
                 }
            }
            
        } else if (!state.isLoading && !state.user && !targetUserId) {
             goto('/');
        }
    });

    return () => {
        unsubscribe();
    };
  });

  async function loadGarden(userId: string, date?: string) {
      if (!userId) return; // Safety
      
      loading = true;
      error = null;
      
      // Fetch user's goal first
      await fetchUserGoal(userId);
      
      try {
          let userData: any = null;

          if (date) {
              // Fetch History
              console.log(`Fetching history for ${userId} on ${date}`);
              const { data, error: histError } = await supabase
                  .from('garden_history')
                  .select('facebook_data, weather_auto, weather_manual')
                  .eq('user_id', userId)
                  .eq('snapshot_date', date)
                  .single();
              
              if (histError) {
                  // User requested: "logically I should not go to this date if no garden present"
                  // "I should simply be on home page with a error message"
                  console.warn('History not found, redirecting home');
                  goto(`/?history_error=No garden grew on ${date}`);
                  return;
              } else {
                  userData = data.facebook_data;
              }
          } 
          
          // Always fetch profile to get the assigned_model and current name
          const { data: profile, error: profileError } = await supabase
              .from('profiles')
              .select('*')
              .eq('id', userId)
              .single();

           if (profileError) throw profileError;
           
           if (profile) {
               targetUserName = profile.username || profile.facebook_data?.name || 'Unknown';
               assignedModel = profile.assigned_model || 'tree/1-young-oak-seedling.glb';
               if (assignedModel && !assignedModel.endsWith('.glb')) {
                    assignedModel += '.glb';
               }
               
               // Load runes and milestones data
               runePoints = profile.rune_points || 0;
               claimedMilestones = profile.milestones_claimed || {};
               
               // If we didn't get history data (or didn't ask), use current profile data
               if (!userData && !date) {
                   userData = profile.facebook_data;
               }
           }

           if (userData) {
                // Store facebook data for milestones
                facebookData = userData;
                
                // Calculate claimable milestones
                const claimable = getClaimableMilestones(userData, claimedMilestones);
                claimableCount = claimable.length;
                
                const scores = analyzeUserActivity(userData);
                socialDensity = scores.socialDensity;
                productiveDensity = scores.productiveDensity;

                // Extract Posts Count (proxy for Life Activity)
                const posts = userData.additional_data?.posts?.data || [];
                activityCount = posts.length; 
                console.log('Activity (Posts) Data:', posts);

                // Calculate foundation metrics
                foundationMetrics = getAllFoundationMetrics(userData);

                // Calculate goal progress if goal exists
                if (userGoal) {
                    currentValue = getCurrentValue(userGoal.goal_type, userData);
                    progress = calculateProgress(currentValue, userGoal.target_value);
                }
           }

      } catch (e: any) {
          console.error('Error loading garden:', e);
          error = e.message;
          assignedModel = 'generated_tree_v1.glb';
      } finally {
          loading = false;
      }
  }

  function captureSnapshot() {
    try {
      // Find the canvas element (Threlte creates a canvas)
      const canvas = document.querySelector('canvas');
      if (!canvas) {
        console.error('Canvas not found');
        return;
      }

      // Hide goal leaves before screenshot
      hideGoalLeavesForScreenshot = true;

      // For WebGL canvases, we need to wait a frame for the render to complete
      requestAnimationFrame(() => {
        requestAnimationFrame(() => {
          try {
            // Convert canvas to blob
            canvas.toBlob((blob) => {
              // Restore goal leaves after screenshot
              hideGoalLeavesForScreenshot = false;
              
              if (!blob) {
                console.error('Failed to create blob from canvas');
                // Try alternative method using toDataURL
                try {
                  const dataUrl = canvas.toDataURL('image/png');
                  const link = document.createElement('a');
                  const timestamp = new Date().toISOString().replace(/[:.]/g, '-');
                  const filename = `yggdrasil-garden-${timestamp}.png`;
                  
                  link.href = dataUrl;
                  link.download = filename;
                  document.body.appendChild(link);
                  link.click();
                  document.body.removeChild(link);
                } catch (e) {
                  console.error('Alternative method also failed:', e);
                }
                return;
              }

              // Create download link
              const url = URL.createObjectURL(blob);
              const link = document.createElement('a');
              const timestamp = new Date().toISOString().replace(/[:.]/g, '-');
              const filename = `yggdrasil-garden-${timestamp}.png`;
              
              link.href = url;
              link.download = filename;
              document.body.appendChild(link);
              link.click();
              document.body.removeChild(link);
              URL.revokeObjectURL(url);
            }, 'image/png');
          } catch (e) {
            // Restore goal leaves on error
            hideGoalLeavesForScreenshot = false;
            console.error('Error in delayed capture:', e);
          }
        });
      });
    } catch (e) {
      // Restore goal leaves on error
      hideGoalLeavesForScreenshot = false;
      console.error('Error capturing snapshot:', e);
    }
  }

  async function fetchUserGoal(userId: string) {
      try {
          const { data, error } = await supabase
              .from('user_goals')
              .select('goal_type, target_value')
              .eq('user_id', userId)
              .single();

          if (!error && data) {
              userGoal = data;
          }
      } catch (e) {
          console.error('Error fetching goal:', e);
      }
  }

  // Handle milestone claim updates
  function handleMilestoneUpdate(event: CustomEvent<{ runePoints: number; claimedMilestones: Record<string, boolean> }>) {
      runePoints = event.detail.runePoints;
      claimedMilestones = event.detail.claimedMilestones;
      // Recalculate claimable count
      if (facebookData) {
          const claimable = getClaimableMilestones(facebookData, claimedMilestones);
          claimableCount = claimable.length;
      }
  }
</script>

<div class="w-full h-screen bg-black overflow-hidden relative">
  
  <!-- Overlay UI -->
  <div class="absolute top-0 left-0 p-6 z-10 text-white pointer-events-none w-full flex justify-between items-start">
    <div>
        <h1 class="text-3xl font-bold mb-2 text-transparent bg-clip-text bg-gradient-to-r from-green-400 to-blue-500">
        {#if selectedDate}
            {isOwner ? 'My Past Garden' : `${targetUserName}'s Past Garden`}
            <span class="block text-sm font-normal text-gray-400 mt-1">{selectedDate}</span>
        {:else}
            {#if isOwner}
                My Garden
            {:else}
                {targetUserName ? `${targetUserName}'s Garden` : 'Garden'}
            {/if}
        {/if}
        </h1>
        <p class="text-sm text-gray-300">
        {#if loading}
            Loading tree...
        {:else if error}
            <span class="text-red-400">{error}</span>
        {:else}
            <span class="text-xs text-gray-400">
            Activity (Posts): {activityCount} | Social: {socialDensity.toFixed(2)} | Professional: {productiveDensity.toFixed(2)}
            </span>
        {/if}
        </p>
    </div>
    
    <!-- Action Buttons (only show on own current garden) -->
    {#if isOwner && !selectedDate}
      <div class="flex flex-col gap-2 pointer-events-auto">
        <!-- Rune Points & Milestones Button -->
        <button
          on:click={() => showMilestonesPanel = true}
          class="relative w-24 h-12 flex items-center justify-center gap-2 bg-amber-500/10 backdrop-blur-md rounded-full border border-amber-500/30 hover:bg-amber-500/20 hover:border-amber-400 transition-all duration-300"
          title="View Milestones"
        >
          <span class="text-xl text-amber-400">ᚱ</span>
          <span class="text-amber-400 font-bold">{runePoints}</span>
          {#if claimableCount > 0}
            <span class="absolute -top-1 -right-1 w-5 h-5 bg-green-500 text-white text-xs font-bold rounded-full flex items-center justify-center animate-pulse">
              {claimableCount}
            </span>
          {/if}
        </button>

        <!-- Shop Button -->
        <a
          href="/shop"
          class="w-24 h-12 flex items-center justify-center gap-2 bg-emerald-500/10 backdrop-blur-md rounded-full border border-emerald-500/30 hover:bg-emerald-500/20 hover:border-emerald-400 transition-all duration-300"
          title="Tree Shop"
        >
          <span class="text-lg">🌳</span>
          <span class="text-emerald-400 text-sm font-medium">Shop</span>
        </a>

        <!-- Snapshot Button -->
        <button
          on:click={captureSnapshot}
          class="w-24 h-12 flex items-center justify-center bg-white/10 backdrop-blur-md rounded-full border border-white/20 hover:bg-white/20 transition-all duration-300 text-white group"
          title="Download Snapshot"
        >
          <svg class="w-6 h-6 group-hover:scale-110 transition-transform duration-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 9a2 2 0 012-2h.93a2 2 0 001.664-.89l.812-1.22A2 2 0 0110.07 4h3.86a2 2 0 011.664.89l.812 1.22A2 2 0 0018.07 7H19a2 2 0 012 2v9a2 2 0 01-2 2H5a2 2 0 01-2-2V9z" />
            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 13a3 3 0 11-6 0 3 3 0 016 0z" />
          </svg>
        </button>
      </div>
    {/if}
  </div>

  <div class="w-full h-full" style="pointer-events: auto;">
    {#if assignedModel}
      <TreeScene 
        modelName={assignedModel} 
        socialDensity={socialDensity}
        productiveDensity={productiveDensity}
        goalProgress={progress}
        {currentValue}
        targetValue={userGoal?.target_value || 0}
        goalType={userGoal?.goal_type || null}
        showRealmMarkers={true}
        hideGoalLeaves={hideGoalLeavesForScreenshot}
        hideOverlays={showRealmJournal || showMilestonesPanel}
        on:openJournal={handleOpenJournal}
      />
    {/if}
  </div>

  <!-- Realm Journal Modal -->
  {#if selectedRealmForJournal && viewerId}
    <RealmJournal 
      realm={selectedRealmForJournal}
      userId={viewerId}
      isOpen={showRealmJournal}
      on:close={() => { showRealmJournal = false; selectedRealmForJournal = null; }}
    />
  {/if}

  <!-- Foundation Markers (Left Sidebar) -->
  {#if foundationMetrics && !loading}
    <div class="absolute left-4 top-1/2 -translate-y-1/2 flex flex-col gap-6 z-20">
      
      <!-- Branches (Expression) -->
      <button 
        class="group relative flex items-center justify-center w-14 h-14 rounded-full bg-black/40 border border-blue-500/30 hover:border-blue-400 hover:bg-blue-900/40 transition-all duration-300 backdrop-blur-sm"
        on:click={() => activeFoundation = foundationMetrics?.expression || null}
        title="Expression (Branches)"
      >
        <span class="text-2xl text-blue-400 group-hover:text-blue-200 group-hover:scale-110 transition-transform">
          {foundationMetrics.expression.rune}
        </span>
        <span class="absolute left-full ml-4 px-3 py-1 bg-black/80 rounded text-xs text-blue-200 opacity-0 group-hover:opacity-100 transition-opacity whitespace-nowrap pointer-events-none border border-blue-500/20">
          Expression
        </span>
      </button>

      <!-- Trunk (Connection) -->
      <button 
        class="group relative flex items-center justify-center w-14 h-14 rounded-full bg-black/40 border border-emerald-500/30 hover:border-emerald-400 hover:bg-emerald-900/40 transition-all duration-300 backdrop-blur-sm"
        on:click={() => activeFoundation = foundationMetrics?.connection || null}
        title="Connection (Trunk)"
      >
        <span class="text-2xl text-emerald-400 group-hover:text-emerald-200 group-hover:scale-110 transition-transform">
          {foundationMetrics.connection.rune}
        </span>
        <span class="absolute left-full ml-4 px-3 py-1 bg-black/80 rounded text-xs text-emerald-200 opacity-0 group-hover:opacity-100 transition-opacity whitespace-nowrap pointer-events-none border border-emerald-500/20">
          Connection
        </span>
      </button>

      <!-- Roots (Memory) -->
      <button 
        class="group relative flex items-center justify-center w-14 h-14 rounded-full bg-black/40 border border-amber-500/30 hover:border-amber-400 hover:bg-amber-900/40 transition-all duration-300 backdrop-blur-sm"
        on:click={() => activeFoundation = foundationMetrics?.memory || null}
        title="Memory (Roots)"
      >
        <span class="text-2xl text-amber-400 group-hover:text-amber-200 group-hover:scale-110 transition-transform">
          {foundationMetrics.memory.rune}
        </span>
        <span class="absolute left-full ml-4 px-3 py-1 bg-black/80 rounded text-xs text-amber-200 opacity-0 group-hover:opacity-100 transition-opacity whitespace-nowrap pointer-events-none border border-amber-500/20">
          Memory
        </span>
      </button>

    </div>
  {/if}

  <!-- Foundation Explorer Panel -->
  {#if activeFoundation}
    <FoundationExplorer 
      metrics={activeFoundation} 
      on:close={() => activeFoundation = null} 
    />
  {/if}

  <!-- Milestones Panel -->
  {#if viewerId}
    <MilestonesPanel 
      {facebookData}
      userId={viewerId}
      {claimedMilestones}
      {runePoints}
      isOpen={showMilestonesPanel}
      on:close={() => showMilestonesPanel = false}
      on:update={handleMilestoneUpdate}
    />
  {/if}

  <div class="absolute bottom-6 left-1/2 -translate-x-1/2 z-10">
      <a href="/" class="px-6 py-2 bg-white/10 backdrop-blur-md rounded-full border border-white/20 hover:bg-white/20 transition text-white">
          Back to Home
      </a>
  </div>
</div>
