using Eco.Gameplay.Components;
using Eco.Gameplay.Components.Storage;
using Eco.Gameplay.Garbage;
using Eco.Gameplay.Items;
using Eco.Gameplay.Objects;
using Eco.Gameplay.Skills;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using System.Text.RegularExpressions;

namespace Eco.Mods.EcoWikiDataExporter
{
	public partial class WikiData
    {
        // More "Parameters" of the objects in WorldObjects.json: storages, vehicles and the parts to replace.
        // Each function below adds the values of one subject, and adds nothing to an object that has none
        private static void AddStorageAndVehicleParameters(WorldObject worldObject, Dictionary<string, string> Parameters)
        {
            AddStorageParameters(worldObject, Parameters);
            AddVehicleParameters(worldObject, Parameters);
            AddPartsParameters(worldObject, Parameters);
        }

        private static void AddStorageParameters(WorldObject worldObject, Dictionary<string, string> Parameters)
        {
            if (!worldObject.HasComponent<PublicStorageComponent>()) { return; }
            var StorageComponent = worldObject.GetComponent<PublicStorageComponent>();
            Inventory Storage = StorageComponent.Inventory;

            Parameters["StorageSlots"] = Storage.Stacks.Count().ToString();
            // What it accepts, with the names of the game: "FoodStorageRestriction"
            Parameters["StorageRestrictions"] = string.Join(",", Storage.Restrictions.Select(restriction => restriction.GetType().Name).Distinct());
            // Size of the stacks: 2 is twice the usual size, or the most a slot can hold
            foreach (InventoryRestriction restriction in Storage.Restrictions)
            {
                if (restriction is StackMultiplierRestriction Larger) { Parameters["StackMultiplier"] = WikiFloat(Larger.Multiplier); }
                else if (restriction is StockpileStackRestriction Pile) { Parameters["StackLimit"] = Pile.MaxStackHeight.ToString(); }
                else if (restriction is StackLimitRestriction Limit) { Parameters["StackLimit"] = Limit.MaxItems.ToString(); }
                // In grams. The game keeps the weight limit in a private field
                else if (restriction is WeightRestriction)
                {
                    FieldInfo WeightField = typeof(WeightRestriction).GetFields(BindingFlags.Instance | BindingFlags.NonPublic).First(field => field.FieldType == typeof(WeightComponent));
                    Parameters["StorageMaxWeight"] = ((WeightComponent)WeightField.GetValue(restriction)).MaxWeight.ToString();
                }
            }

            // Food keeps this many times longer
            if (StorageComponent.ShelfLifeMultiplier != 1) { Parameters["ShelfLifeMultiplier"] = WikiFloat(StorageComponent.ShelfLifeMultiplier); }
            // Garbage containers: share of the pollution of the garbage that still reaches the ground
            var WasteRetention = worldObject.GetType().GetCustomAttribute<WasteRetentionAttribute>(true);
            if (WasteRetention != null) { Parameters["WasteRetention"] = WikiFloat(WasteRetention.Ratio); }
        }

        private static void AddVehicleParameters(WorldObject worldObject, Dictionary<string, string> Parameters)
        {
            if (!worldObject.HasComponent<VehicleComponent>() && !worldObject.HasComponent<ElevatorComponent>()) { return; }

            Parameters["VehicleType"] = "Land";
            if (worldObject.HasComponent<BoatComponent>()) { Parameters["VehicleType"] = "Boat"; }
            if (worldObject.HasComponent<ElevatorComponent>()) { Parameters["VehicleType"] = "Elevator"; }
            if (worldObject.HasComponent<VehicleComponent>()) { Parameters["VehicleSpeed"] = WikiFloat(worldObject.GetComponent<VehicleComponent>().MaxSpeed); }

            // Modules that can be installed. The game gives them as a text with links: <link="Item:TruckFlatbedItem">
            if (worldObject.HasComponent<ModularVehicleComponent>())
            {
                string ModuleLinks = worldObject.GetComponent<ModularVehicleComponent>().AttachmentTypesString ?? "";
                var ModuleNames = Regex.Matches(ModuleLinks, "Item:(\\w+)").Select(match => Item.Get(match.Groups[1].Value).DisplayName.NotTranslated).Distinct();
                Parameters["VehicleModules"] = string.Join(",", ModuleNames);
            }
        }

        // Parts that wear out: "2 Iron Wheel,2 Lubricant". The skill and level needed to replace them: "Mechanics,2" (separated by ; if there are several)
        private static void AddPartsParameters(WorldObject worldObject, Dictionary<string, string> Parameters)
        {
            if (!worldObject.HasComponent<PartsComponent>()) { return; }
            var PartsComponent = worldObject.GetComponent<PartsComponent>();

            Parameters["Parts"] = string.Join(",", PartsComponent.PartsRequired.Select(part => part.Quantity + " " + Item.Get(part.TypeName).DisplayName.NotTranslated));
            Parameters["PartsSkills"] = string.Join(";", (PartsComponent.SkillReqs ?? []).Select(skill => Item.Get(skill.SkillType).DisplayName.NotTranslated + "," + skill.Level));
        }
    }
}
