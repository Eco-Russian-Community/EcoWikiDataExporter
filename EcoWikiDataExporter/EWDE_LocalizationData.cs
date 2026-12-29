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
using Eco.Gameplay.Skills;
using Eco.Gameplay.Systems;
using Eco.Gameplay.Systems.Messaging.Chat;
using Eco.Gameplay.Systems.Messaging.Chat.Commands;
using Eco.Mods.TechTree;
using Eco.Shared;
using Eco.Shared.Icons;
using Eco.Shared.IoC;
using Eco.Shared.Localization;
using Eco.Shared.Networking;
using Eco.Shared.Services;
using Eco.Shared.Utils;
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
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using System.Runtime.InteropServices;
using System.Runtime.Loader;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using static Eco.Mods.EcoWikiDataExporter.WikiData;

namespace Eco.Mods.EcoWikiDataExporter
{
	public partial class WikiData
    {
        private static Dictionary<string, TranslateData> LocalizationData = new Dictionary<string, TranslateData>();

        public static void ExportLocalizationData()
        {
            string[] LocStrings =
                {
                    "Tags",
                    "{0} Tag",
                    "Items in Tag",
                    "Tagged Items",
                    "Tags represent a group of items.",
                    "Tags Applying to",
                    "Items",
                    "Used in",
                    "Crafted At",
                    "Crafting",
                    "Crafting Table",
                    "Products",
                    "Ingredients",
                    "Craft time",
                    "Labor",
                    "Skill Requirements",
                    "Experience",
                    "None",
                    "Recipes",
                    "Unlocks",
                    "Eco Credits",
                    "Quantity",
                    "Requires",
                    "Host Cut",
                    "Modder Cut",
                    "Streamer Cut",
                    "Settlement Cut",
                    "Charity Cut",
                    "Produces",
                    "Harvested from Species",
                    "Plugs Into",
                    "Requirements",
                    "Pluggable Modules",
                    "Housing Value",
                    "Can be used as currency, up to {0} per item.",
                    "Effects When Worn",
                    "Can chop",
                    "Pollution Containment",
                    "Reduces the ground pollution of stored waste by {0}.",
                    "When Recycled",
                    "Produced When Crafting",
                    "Generated from",
                    "Recycled from",
                    "May Contain",
                    "Used as Catalyst in",
                    "Ground Pollution",
                    "Air Pollution",
                    "Garbages",
                    "Calories",
                    "Carbs",
                    "Protein",
                    "Fat",
                    "Vitamins",
                    "Nitrogen",
                    "Phosphorus",
                    "Potassium",
                    "Skills",
                    "Profession",
                    "Professions",
                    "{0} Profession",
                    "Specialty",
                    "Specialties",
                    "{0} Specialty",
                    "Talents",
                    "Level",
                    "Specialty Experience Per Level",
                    "Skill Benefits",
                    "{0} is {1}",
                    "Biome",
                    "Biomes",
                    "Animal",
                    "Animals",
                    "Tree",
                    "Trees",
                    "Plant",
                    "Plants",
                    "Marketplace",
                    "Achievements",
                    "Government",
                    "Getting Started",
                    "Housing",
                    "Settlements",
                    "Laws",
                    "Twitch Drops",
                    "Server",
                    "Admin",
                    "User",
                    "DevTier",
                    "Benefits",
                    "Talent Effects",
                    "Required Talent",
                    "Carry Weight: {0}",
                    "Max Calories: {0}",
                    "Calorie Cost: {0}",
                    "Movement Speed: {0}",
                    "Animal Detection Range: {0}",
                    "Backpack Slots: {0}",
                    "Carried Slots: {0}",
                    "Tier",
                    "Mint",

                    // Pages of the specialties
                    "You can only pick one talent per option, so choose wisely!",

                    // Words used by the cards and the tables of the wiki
                    "Name",
                    "Type",
                    "Value",
                    "Yes",
                    "No",
                    "Object",
                    "Food",
                    "Weight",
                    "Color",
                    "Temperature",
                    "Moisture",
                    "Efficiency",
                    "Housing points",
                    "Clothing",
                    "Health",
                    "Modules",
                    "Power",
                    "Min",
                    "Max",
                    "Extreme",
            }
            ;

            foreach (string Loc in LocStrings)
            {
                var LocString = Localization(Loc);
                LocalizationData.Add( Loc, LocString);
            }

            // writes to json file
            string jsonString = JsonConvert.SerializeObject(new { locales = LocalizationData }, Formatting.Indented);
            WriteDictionaryToJsonFile("Localization", jsonString);
        }
    }
}
