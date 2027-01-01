using Eco.Core.Items;
using Eco.Core.Systems;
using Eco.Gameplay.Blocks;
using Eco.Gameplay.Civics.Districts;
using Eco.Gameplay.Civics.Misc;
using Eco.Gameplay.Items;
using Eco.Gameplay.Players;
using Eco.Gameplay.Property;
using Eco.Gameplay.Systems;
using Eco.Gameplay.Systems.Chat;
using Eco.Gameplay.Systems.Messaging.Chat.Commands;
using Eco.Shared.Localization;
using Eco.Shared.Math;
using Eco.Shared.Properties;
using Eco.Shared.Utils;
using Eco.Simulation;
using Eco.Simulation.Agents;
using Eco.Simulation.Types;
using Eco.Simulation.WorldLayers;
using Eco.World;
using Eco.World.Blocks;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Numerics;
using System.Text;
using System.Text.RegularExpressions;
using static Eco.Simulation.Types.PlantSpecies;
using Organism = Eco.Simulation.Agents.Organism;


namespace Eco.Mods.EcoWikiDataExporter
{
    public partial class WikiData
    {
        // Dictionary of trees
        private static SortedDictionary<string, TreeData> TreeDataList = new SortedDictionary<string, TreeData>();

        public static void ExportTreeData()
        {
            IEnumerable<Species> species = EcoSim.AllSpecies.Where(s => s is TreeSpecies);

            foreach (Species s in species)
            {
                TreeSpecies tree = s as TreeSpecies;
                string TreeName = tree.DisplayName.NotTranslated;
                if (!TreeDataList.ContainsKey(TreeName))
                {

                    // Lifetime

                    // TreeData[treeName]["BranchCount"] = $"'{tree.BranchingDef.Count}'";


                    // Seeding and spread customization
                    // TreeData[treeName]["SeedingTime"] = $"'{WikiDouble(tree.SeedingTime)}'";
                    // TreeData[treeName]["SeedingArea"] = $"'{tree.SeedingArea}'";
                    // TreeData[treeName]["PlantAgeToSeed"] = $"'{WikiFloat(tree.PlantAgeToSeed)}'";
                    // TreeData[treeName]["SeedsCount"] = $"'{tree.SeedsCount}'";

                    // Generation
                    // TreeData[treeName]["Height"] = $"'{tree.Height}'";
                    // TreeData[treeName]["ChanceToBeSpawnOutsideOfGroup"] = $"'{WikiFloat(tree.GenerationDefinitions.ChanceToBeSpawnOutsideOfGroup)}'";
                    // TreeData[treeName]["MinDistanceBetweenGroupsMin"] = $"'{tree.GenerationDefinitions.MinDistanceBetweenGroups.Min}'";
                    // TreeData[treeName]["MinDistanceBetweenGroupsMax"] = $"'{tree.GenerationDefinitions.MinDistanceBetweenGroups.Max}'";
                    // TreeData[treeName]["PlantsInGroupMin"] = $"'{tree.GenerationDefinitions.PlantsInGroup.Min}'";
                    // TreeData[treeName]["PlantsInGroupMax"] = $"'{tree.GenerationDefinitions.PlantsInGroup.Max}'";
                    // TreeData[treeName]["CountOfClustersMin"] = $"'{tree.GenerationDefinitions.CountOfClusters.Min}'";
                    // TreeData[treeName]["CountOfClustersMax"] = $"'{tree.GenerationDefinitions.CountOfClusters.Max}'";
                    // TreeData[treeName]["RadiusOfGroupMin"] = $"'{tree.GenerationDefinitions.RadiusOfGroup.Min}'";
                    // TreeData[treeName]["RadiusOfGroupMax"] = $"'{tree.GenerationDefinitions.RadiusOfGroup.Max}'";
                    // TreeData[treeName]["ClusterRadiusInWorldSizeMin"] = $"'{WikiFloat(tree.GenerationDefinitions.ClusterRadiusInWorldSize.Min)}'";
                    // TreeData[treeName]["ClusterRadiusInWorldSizeMax"] = $"'{WikiFloat(tree.GenerationDefinitions.ClusterRadiusInWorldSize.Max)}'";

                    // as Food
                    // TreeData[treeName]["CalorieValue"] = $"'{tree.CalorieValue}'";

                    // Resources
                    // TreeData[treeName]["PostHarvestingGrowth"] = $"'{tree.PostHarvestingGrowth}'";
                    // TreeData[treeName]["PickableAtPercent"] = $"'{tree.PickableAtPercent}'";
                    // TreeData[treeName]["ResourceBonusAtGrowth"] = $"'{Percent(tree.ResourceBonusAtGrowth)}'";
                    // TreeData[treeName]["LogHealth"] = $"'{tree.LogHealth}'";
                    
                    // TreeData[treeName]["BlockType"] = $"'{tree.BlockType.Name}'";

                    SortedDictionary<string, string> TreeResourceList = new SortedDictionary<string, string>();
                    if (tree.ResourceList != null)
                    {
                        foreach (SpeciesResource resource in tree.ResourceList)
                        {
                            string resourcename = Item.Get(resource.ResourceType.Name).DisplayName.NotTranslated;
                            TreeResourceList.Add(resourcename, WikiFloat(resource.ResourceRange.Min) + "," + WikiFloat(resource.ResourceRange.Max) + "," + Percent(resource.ResourceChance));
                        }
                    }

                    SortedDictionary<string, string> TreeDebrisResourceList = new SortedDictionary<string, string>();
                    if (tree.DebrisResources != null)
                    {
                        foreach (var debrisresources in tree.DebrisResources)
                        {
                            string resourcename = Item.Get(debrisresources.Key.Name).DisplayName.NotTranslated;
                            TreeDebrisResourceList.Add(resourcename, WikiFloat(debrisresources.Value.Min) + "," + WikiFloat(debrisresources.Value.Max));
                        }
                    }

                    SortedDictionary<string, string> TreeTrunkResourceList = new SortedDictionary<string, string>();
                    if (tree.TrunkResources != null)
                    {
                        foreach (var trunkresources in tree.TrunkResources)
                        {
                            string resourcename = Item.Get(trunkresources.Key.Name).DisplayName.NotTranslated;
                            TreeTrunkResourceList.Add(resourcename, WikiFloat(trunkresources.Value.Min) + "," + WikiFloat(trunkresources.Value.Max));
                        }
                    }


                    SortedDictionary<string, string> TreeCapacityList = new SortedDictionary<string, string>();
                    if (tree.CapacityConstraints != null)
                    {
                        foreach (CapacityConstraint capacity in tree.CapacityConstraints)
                        {
                            TreeCapacityList.Add(capacity.CapacityLayerName.AddSpacesBetweenCapitals(), WikiFloat(capacity.ConsumedCapacityPerPop));
                        }
                    }

                    SortedDictionary<string, string> TreeResourceConstraintList = new SortedDictionary<string, string>();
                    if (tree.ResourceConstraints != null)
                    {
                        foreach (ResourceConstraint resource in tree.ResourceConstraints)
                        {
                            TreeResourceConstraintList.Add(resource.LayerName.AddSpacesBetweenCapitals(), WikiFloat(resource.HalfSpeedConcentration) + "," + WikiFloat(resource.MaxResourceContent));
                        }
                    }


                    TreeData treedata = new TreeData
                    {
                        ID = tree.Name + "Species",
                        Name = Localization(TreeName),
                        Calories = WikiFloat(tree.CalorieValue),
                        MaturityAgeDays = WikiFloat(tree.MaturityAgeDays),
                        StartBiome = tree.GenerationDefinitions.StartBiomes.AddSpacesBetweenCapitals(),

                        TreeHealth = WikiFloat(tree.TreeHealth),
                        TreeDensity = WikiFloat(tree.Density),

                        DebrisType = tree.DebrisType.Name,
                        ChanceToSpawnDebris = Percent(tree.ChanceToSpawnDebris),

                        ResourceList = TreeResourceList,
                        DebrisResourceList = TreeDebrisResourceList,
                        TrunkResourceList = TreeTrunkResourceList,

                        CapacityConstraints = TreeCapacityList,
                        ResourceConstraints = TreeResourceConstraintList,

                        ExtremeTemperatureRangeMin = WorldTemp(tree.TemperatureExtremes.Min),
                        IdealTemperatureRangeMin = WorldTemp(tree.IdealTemperatureRange.Min),
                        IdealTemperatureRangeMax = WorldTemp(tree.IdealTemperatureRange.Max),
                        ExtremeTemperatureRangeMax = WorldTemp(tree.TemperatureExtremes.Max),

                        ExtremeMoistureRangeMin = Percent(tree.MoistureExtremes.Min),
                        IdealMoistureRangeMin = Percent(tree.IdealMoistureRange.Min),
                        IdealMoistureRangeMax = Percent(tree.IdealMoistureRange.Max),
                        ExtremeMoistureRangeMax = Percent(tree.MoistureExtremes.Max),

                        ExtremeWaterRangeMin = Percent(tree.WaterExtremes.Min),
                        IdealWaterRangeMin = Percent(tree.IdealWaterRange.Min),
                        IdealWaterRangeMax = Percent(tree.IdealWaterRange.Max),
                        ExtremeWaterRangeMax = Percent(tree.WaterExtremes.Max),

                        PollutionMin = Percent(tree.PollutionDensityTolerance),
                        PollutionMax = Percent(tree.MaxPollutionDensity),

                        CO2TonsPerDay = WikiFloat(tree.ReleasesCO2TonsPerDay)
                    };

                    TreeDataList.Add(TreeName, treedata);

                }
            }
            // writes to json file
            string TreeDataListjsonString = JsonConvert.SerializeObject(new { trees = TreeDataList }, Formatting.Indented);
            WriteDictionaryToJsonFile("Trees", TreeDataListjsonString);
        }
    }
}
