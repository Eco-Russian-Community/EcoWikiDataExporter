using Eco.Core.Controller;
using Eco.Core.Plugins;
using Eco.Core.Plugins.Interfaces;
using Eco.Core.Utils;
using Eco.Gameplay.Blocks;
using Eco.Gameplay.Components;
using Eco.Gameplay.EcopediaRoot;
using Eco.Gameplay.Housing.PropertyValues;
using Eco.Gameplay.Items;
using Eco.Gameplay.Items.Recipes;
using Eco.Gameplay.Objects;
using Eco.Gameplay.Players;
using Eco.Gameplay.Rooms;
using Eco.Gameplay.Systems;
using Eco.Gameplay.Systems.Messaging.Chat;
using Eco.Gameplay.Systems.Messaging.Chat.Commands;
using Eco.Mods.TechTree;
using Eco.Shared;
using Eco.Shared.Icons;
using Eco.Shared.IoC;
using Eco.Shared.Items;
using Eco.Shared.Localization;
using Eco.Shared.Math;
using Eco.Shared.Networking;
using Eco.Shared.Utils;
using Eco.WorldGenerator;
using Newtonsoft.Json;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Collections.Immutable;
using System.ComponentModel;
using System.Diagnostics;
using System.Diagnostics.CodeAnalysis;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Numerics;
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using System.Runtime.InteropServices;
using System.Runtime.Loader;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;

namespace Eco.Mods.EcoWikiDataExporter
{
	public partial class WikiData
    {
        public class EcoVersionData
        {
            public string FullVersion { get; set; }
            public string VersionNumber { get; set; } 
            public string Branch { get; set; }
        }
        public class TranslateData
        {
            public string English { get; set; }
            public string Russian { get; set; }
            public string German { get; set; }
            public string French { get; set; }
            public string Japanese { get; set; }
        }

        public class MarketplaceData
        {
            public string Category { get; set; }
            public string Price { get; set; }
            public string Quantity { get; set; }
            public string Achievement { get; set; }
        }

        public class AchievementData
        {
            public TranslateData Name { get; set; }
            public TranslateData Description { get; set; }
            public string IconName { get; set; }
        }

        public class TagData
        {
            public string ID { get; set; }
            public TranslateData Name { get; set; }
            public bool Hidden { get; set; }
            public bool IsVisibleInTooltip { get; set; }
            public bool IsVisibleInEcopedia { get; set; }
            public bool IsVisibleInFilter { get; set; }
            public List<string> Items { get; set; }
        }

        public class SkillData
        {
            public TranslateData Name { get; set; }
            public TranslateData Description { get; set; }
            public string SkillID { get; set; }
            public int MaxLevel { get; set; }
            public int Tier { get; set; }
            public int SpecialtyCost { get; set; }
            public bool IsRoot { get; set; }
            public string RootSkill { get; set; }
            public bool PlayerDefaultSkill { get; set; }
        }

        public class RoomTierData
        {
            public string SoftCap { get; set; }
            public string HardCap { get; set; }
            public string Percent { get; set; }
        }

        public class RoomData
        {
            public TranslateData Name { get; set; }
            public bool IsRoom { get; set; }
            public bool NegatesValue { get; set; }
            public string Percent { get; set; }
            public string Color { get; set; }
        }

        // SupportingRooms

        public class CommandData
        {
            public string Command { get; set; }
            public string Level { get; set; }
            public string ShortCut { get; set; }
            public string Parent { get; set; }
            public TranslateData Description { get; set; }
            public Dictionary <string, string> Parameters { get; set; }
        }

        public class TalentData
        {
            public TranslateData Name { get; set; }
            public TranslateData Description { get; set; }
            public string ID { get; set; }
            public string Skill { get; set; }
            public int Level { get; set; }
            public int StarCost { get; set; }
            public int MaxTalentLevel { get; set; }
        }

        public class ItemData
        {
            public string ID { get; set; }
            public TranslateData Name { get; set; }
            public TranslateData Description { get; set; }
            public bool Hidden { get; set; }
            public int Tier { get; set; }
            public int Weight { get; set; }
            public bool Carried { get; set; }
            public int MaxStackSize { get; set; }
            public string Types { get; set; }
            public List<string> Tags { get; set; }
            public Dictionary<string, string> SalvageCost { get; set; }

            [JsonProperty(NullValueHandling = NullValueHandling.Ignore)] // only written for the blocks that have these values
            public BlockStrengthData BlockStrength { get; set; }

        }

        // Values of a block for structural integrity, with the names of the game
        public class BlockStrengthData
        {
            public int CantileverStrength { get; set; } // "Horizontal support" in the game
            public int LoadCapacity { get; set; } // "Supported weight"
            public string BlockWeight { get; set; } // "Own weight"
        }

        public class FoodData
        {
            public string Calories { get; set; }
            public string Carbs { get; set; }
            public string Protein { get; set; }
            public string Fat { get; set; }
            public string Vitamins { get; set; }
            public string ShelfLife { get; set; }
        }

        public class FertilizerData
        {
            public string Nitrogen { get; set; }
            public string Phosphorus { get; set; }
            public string Potassium { get; set; }
        }

        public class SeedData
        {
            public string Species { get; set; }
        }

        public class ClothingData
        {
            public string AvatarSlot { get; set; }
            public bool StartClothing { get; set; }
            public bool Hidden { get; set; }
            public Dictionary<string, string> FlatStats { get; set; }
        }



        public class ToolData
        {
            public string ToolType { get; set; }
            public bool Hidden { get; set; }
            public string Tier { get; set; }
            public string CaloriesBurn { get; set; }
            public bool Weapon { get; set; }
            public string Damage { get; set; }
            public string MaxTake { get; set; }
            public bool DevTool { get; set; }
        }

        public class FuelData
        {
            public string Power { get; set; }
        }

        public class WorldObjectData
        {
            public string Name { get; set; }
            public string Size { get; set; }
            public int Tier { get; set; }
            public string Components { get; set; }
            public Dictionary<string, string> Parameters { get; set; }
        }

        public class RecipeData
        {
            public string CraftTime { get; set; }
            public string Experience { get; set; }
            public string LaborInCalories { get; set; }
            public string RequiredSkill { get; set; }
            public string RequiresModule { get; set; }
            public string RequiresTalent { get; set; }
            public string CraftingTable { get; set; }
            public bool RequiresBlueprint { get; set; }
            public SortedDictionary<string, RecipeIngredientData> Ingredients { get; set; }
            public SortedDictionary<string, RecipeProductData> Products { get; set; }
            public SortedDictionary<string, RecipeGarbageData> Garbages { get; set; }
        }

        public class RecipeIngredientData
        {
            public string Type { get; set; }
            public string Name { get; set; }
            public string ID { get; set; }
            public string Quantity { get; set; }
            public bool IsStatic { get; set; }
        }

        public class RecipeProductData
        {
            public string Name { get; set; }
            public string ID { get; set; }
            public string Type { get; set; }
            public string Quantity { get; set; }
            public bool IsStatic { get; set; }
        }

        public class RecipeGarbageData
        {
            public string Name { get; set; }
            public string ID { get; set; }
            public string Quantity { get; set; }
        }

        public class TreeData
        {
            public string ID { get; set; }
            public TranslateData Name { get; set; }
            public string Calories { get; set; }
            public string MaturityAgeDays { get; set; }
            public string StartBiome { get; set; }
            public string TreeHealth { get; set; }
            public string TreeDensity { get; set; }
            public string DebrisType { get; set; }
            public string ChanceToSpawnDebris { get; set; }
            public SortedDictionary<string, string> ResourceList { get; set; }
            public SortedDictionary<string, string> DebrisResourceList { get; set; }
            public SortedDictionary<string, string> TrunkResourceList { get; set; }
            public SortedDictionary<string, string> CapacityConstraints { get; set; }
            public SortedDictionary<string, string> ResourceConstraints { get; set; }
            public int ExtremeTemperatureRangeMin { get; set; }
            public int IdealTemperatureRangeMin { get; set; }
            public int IdealTemperatureRangeMax { get; set; }
            public int ExtremeTemperatureRangeMax { get; set; }
            public string ExtremeMoistureRangeMin { get; set; }
            public string IdealMoistureRangeMin { get; set; }
            public string IdealMoistureRangeMax { get; set; }
            public string ExtremeMoistureRangeMax { get; set; }
            public string ExtremeWaterRangeMin { get; set; }
            public string IdealWaterRangeMin { get; set; }
            public string IdealWaterRangeMax { get; set; }
            public string ExtremeWaterRangeMax { get; set; }
            public string PollutionMin { get; set; }
            public string PollutionMax { get; set; }
            public string CO2TonsPerDay { get; set; }

        }


        public class PlantData
        {
            public string ID { get; set; }
            public TranslateData Name { get; set; }
            public string MaturityAgeDays { get; set; }
            public string StartBiome { get; set; }
            public bool WaterPlant { get; set; }
            public bool IsHarvestable { get; set; }
            public bool IsDiggable { get; set; }
            public bool IsReapable { get; set; }
            public int Height { get; set; }
            public string Calories { get; set; }
            public SortedDictionary<string, string> ResourceList { get; set; }
            public SortedDictionary<string, string> CapacityConstraints { get; set; }
            public SortedDictionary<string, string> ResourceConstraints { get; set; }
            public string ResourceBonusAtGrowth { get; set; }
            public string PostHarvestingGrowth { get; set; }
            public string PickableAtPercent { get; set; }
            public string MaxGrowthRate { get; set; }
            public string MaxDeathRate { get; set; }
            public int ExtremeTemperatureRangeMin { get; set; }
            public int IdealTemperatureRangeMin { get; set; }
            public int IdealTemperatureRangeMax { get; set; }
            public int ExtremeTemperatureRangeMax { get; set; }
            public string ExtremeMoistureRangeMin { get; set; }
            public string IdealMoistureRangeMin { get; set; }
            public string IdealMoistureRangeMax { get; set; }
            public string ExtremeMoistureRangeMax { get; set; }
            public string ExtremeWaterRangeMin { get; set; }
            public string IdealWaterRangeMin { get; set; }
            public string IdealWaterRangeMax { get; set; }
            public string ExtremeWaterRangeMax { get; set; }
            public string PollutionMin { get; set; }
            public string PollutionMax { get; set; }
            public string CO2TonsPerDay { get; set; }

        }

        public class AnimalData
        {
            public string ID { get; set; }
            public TranslateData Name { get; set; }
            public TranslateData Description { get; set; }
            public string Health { get; set; }
            public string Calories { get; set; }
            public string HerdSize { get; set; }
            public string HerdRadius { get; set; }            
            public string MaturityAgeDays { get; set; }
            public string Behavior { get; set; }
            public string FoodSources { get; set; }
            public SortedDictionary<string, string> ResourceList { get; set; }
            public string CO2TonsPerDay { get; set; }
        }

        public class BiomeData
        {
            public string ID { get; set; }
            public TranslateData Name { get; set; }
            public TranslateData Description { get; set; }
            public string WorldLayer { get; set; }
            public string Color { get; set; }
            public bool IsOcean { get; set; }
            public string PrevailingRockType { get; set; }
            public string ElevationRangeMin { get; set; }
            public string ElevationRangeMax { get; set; }
            public int TemperatureRangeMin { get; set; }
            public int TemperatureRangeMax { get; set; }
            public string MoistureRangeMin { get; set; }
            public string MoistureRangeMax { get; set; }
            public string UpperHeight { get; set; }

        }

        public class GeologyData 
        {
            public string BiomeName { get; set; }
            public string BlockType { get; set; }
            public string DepthRangeMin { get; set; }
            public string DepthRangeMax { get; set; }
            public SortedDictionary<string, GeologyLayerData> SubLayers  { get; set; }
        }

        public class GeologyLayerData
        {
            public string LayerType { get; set; }
            public string BlockType { get; set; }
            public string DepthRangeMin { get; set; }
            public string DepthRangeMax { get; set; }
            public string DepositDepthRangeMin { get; set; }
            public string DepositDepthRangeMax { get; set; }
            public string BlocksCountRangeMin { get; set; }
            public string BlocksCountRangeMax { get; set; }
            public bool SpawnAtLeastOne { get; set; }
            public string PercentChance { get; set; }
            public List<Vector3> DirectionWeights { get; set; }
            public List<Vector3> WeightVariance { get; set; }
        }

    }
}