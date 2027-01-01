using Eco.Core.Controller;
using Eco.Core.Plugins;
using Eco.Core.Plugins.Interfaces;
using Eco.Core.Utils;
using Eco.Gameplay.Blocks;
using Eco.Gameplay.Civics.GameValues.Values;
using Eco.Gameplay.Components;
using Eco.Gameplay.Items;
using Eco.Gameplay.Objects;
using Eco.Gameplay.Players;
using Eco.Gameplay.Property;
using Eco.Gameplay.Systems;
using Eco.Gameplay.Systems.Messaging.Chat;
using Eco.Gameplay.Systems.Messaging.Chat.Commands;
using Eco.Gameplay.Utils;
using Eco.Shared;
using Eco.Shared.Icons;
using Eco.Shared.IoC;
using Eco.Shared.Items;
using Eco.Shared.Localization;
using Eco.Shared.Logging;
using Eco.Shared.Networking;
using Eco.Shared.Utils;
using Eco.Simulation;
using Eco.Simulation.Agents;
using Eco.Simulation.Types;
using Eco.World.Blocks;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Collections.Immutable;
using System.ComponentModel;
using System.Diagnostics;
using System.Diagnostics.CodeAnalysis;
using System.Drawing;
using System.Globalization;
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
using static Eco.Mods.EcoWikiDataExporter.WikiData;

namespace Eco.Mods.EcoWikiDataExporter
{
	public partial class WikiData
    {
        // dictionary of animals and their dictionary of stats
        private static SortedDictionary<string, AnimalData> AnimalDataList = new SortedDictionary<string, AnimalData>();

        public static void ExportAnimalData()
        {

         IEnumerable<Species> species = EcoSim.AllSpecies.Where(s => s is AnimalSpecies);
            foreach (Species s in species)
            {
                AnimalSpecies animal = s as AnimalSpecies;
                string AnimalName = animal.DisplayName.NotTranslated;
                if (!AnimalDataList.ContainsKey(AnimalName))
                {

                    // Behavior list: IsPredator, AttacksPlayer, CanTakeFood, IsTameable, IsDomesticated, Swimming, CanSwimNearCoast, IsFishable, Nocturnal, Aquatic
                    List<int> AnimalBehaviorList =
                        [
                            animal?.Flags.HasFlag(SpeciesFlags.IsPredator) == true ? 1 : 0,
                            animal?.Flags.HasFlag(SpeciesFlags.AttacksPlayer) == true ? 1 : 0,
                            animal?.Flags.HasFlag(SpeciesFlags.CanTakeFood) == true ? 1 : 0,
                            //animal?.Flags.HasFlag(SpeciesFlags.IsTameable) == true ? 1 : 0,
                            //animal?.Flags.HasFlag(SpeciesFlags.IsDomesticated) == true ? 1 : 0,
                            animal.Swimming ? 1 : 0,
                            animal.CanSwimNearCoast ? 1 : 0,
                            animal.IsFishable ? 1 : 0,
                            animal.Nocturnal ? 1 : 0,
                            animal.Aquatic ? 1 : 0,
                            
                        ];


                    // Attack


                    // AnimalData[animalName]["TooCloseDistance"] = $"'{WikiFloat(animal.TooCloseDistance)}'";
                    // AnimalData[animalName]["MaxVisibilityDistance"] = $"'{WikiFloat(animal.MaxVisibilityDistance)}'";
                    // AnimalData[animalName]["MaxVisibilityAngle"] = $"'{WikiFloat(animal.MaxVisibilityAngle)}'";
                    // AnimalData[animalName]["AttackRange"] = $"'{WikiFloat(animal.AttackRange)}'";
                    // AnimalData[animalName]["ChanceToAttack"] = $"'{WikiFloat(animal.ChanceToAttack)}'";
                    // AnimalData[animalName]["ChanceToAttackUnprovoked"] = $"'{WikiFloat(animal.ChanceToAttackUnprovoked)}'";
                    // AnimalData[animalName]["AttackUnprovokedDistance"] = $"'{WikiFloat(animal.AttackUnprovokedDistance)}'";
                    // AnimalData[animalName]["ChanceOfAlertNoise"] = $"'{WikiFloat(animal.ChanceOfAlertNoise)}'";
                    // AnimalData[animalName]["AnimalDamage"] = $"'{WikiFloat(animal.AnimalDamage)}'";
                    // AnimalData[animalName]["PlayerDamage"] = $"'{WikiFloat(animal.PlayerDamage)}'";


                    //Food Sources
                    var FoodSource = animal.FoodSourcesSpecies;
                    string FoodSourceList = "";
                    foreach (Species sp in FoodSource)
                    {
                        if (FoodSourceList == "") { FoodSourceList = sp.DisplayName.NotTranslated; }
                        else { FoodSourceList = FoodSourceList + "," + sp.DisplayName.NotTranslated;  }
                    }                                      

                    // Resources
                    SortedDictionary<string, string> AnimalResourceList = new SortedDictionary<string, string>();
                    if (animal.ResourceList != null)
                    {
                        foreach (SpeciesResource resource in animal.ResourceList)
                        {
                            string resourcename = Item.Get(resource.ResourceType.Name).DisplayName.NotTranslated;
                            AnimalResourceList.Add(resourcename, WikiFloat(resource.ResourceRange.Min) + "," + WikiFloat(resource.ResourceRange.Max) + "," + Percent(resource.ResourceChance));
                        }
                    }

                    // Population Growth
                    // AnimalData[animalName]["TimeTill50PercentCloserToMaxInHours"] = $"'{WikiFloat(animal.TimeTill50PercentCloserToMaxInHours)}'";
                    // AnimalData[animalName]["MaxGrowthRatePerHour"] = $"'{WikiFloat(animal.MaxGrowthRatePerHour)}'";
                    // AnimalData[animalName]["TimeToSpread1ToNeighborInHours"] = $"'{WikiFloat(animal.TimeToSpread1ToNeighborInHours)}'";

                    string AnimalDescription = animal.Aquatic ? "None" : animal.DisplayDescription.NotTranslated;
                    AnimalData animaldata = new AnimalData
                    {
                        ID = animal.Name + "Species",
                        Name = Localization(AnimalName),
                        Description = Localization(AnimalDescription),
                        Health = WikiFloat(animal.Health),
                        Calories = WikiFloat(animal.CalorieValue),
                        MaturityAgeDays = WikiFloat(animal.MaturityAgeDays),
                        HerdSize = WikiFloat(animal.HerdSize.Min) + "," + WikiFloat(animal.HerdSize.Max),
                        HerdRadius = WikiFloat(animal.HerdRadius),

                        Behavior = string.Join(",", AnimalBehaviorList),

                        FoodSources = FoodSourceList,
                        ResourceList = AnimalResourceList,
                        CO2TonsPerDay = WikiFloat(animal.ReleasesCO2TonsPerDay),
                    };

                    AnimalDataList.Add(AnimalName, animaldata);
                }
            }

        // writes to json file
        string AnimalDataListjsonString = JsonConvert.SerializeObject(new { animals = AnimalDataList }, Formatting.Indented);
        WriteDictionaryToJsonFile("Animals", AnimalDataListjsonString);

        }

    }
}
