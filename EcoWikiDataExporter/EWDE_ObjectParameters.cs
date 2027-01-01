using Eco.Gameplay.Components;
using Eco.Gameplay.Components.Storage;
using Eco.Gameplay.Garbage;
using Eco.Gameplay.Items;
using Eco.Gameplay.Modules;
using Eco.Gameplay.Objects;
using Eco.Gameplay.Property;
using Eco.Shared.Utils;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;

namespace Eco.Mods.EcoWikiDataExporter
{
	public partial class WikiData
    {
        // More "Parameters" of the objects in WorldObjects.json, next to MountSeats and RoomCategory.
        // Each function below adds the values of one subject, and adds nothing to an object that has none
        private static void AddObjectParameters(WorldObject worldObject, Item item, Dictionary<string, string> Parameters)
        {
            AddPowerParameters(worldObject, Parameters);
            AddFuelParameters(worldObject, Parameters);
            AddRoomParameters(worldObject, Parameters);
            AddModuleParameters(item, Parameters);
            AddRecyclingParameters(worldObject, Parameters);
            AddSortingParameters(worldObject, Parameters);
        }

        // Power the object uses, in watts, and the kind of its power grid: "Electric Power" or "Mechanical Power". A generator only has the kind
        private static void AddPowerParameters(WorldObject worldObject, Dictionary<string, string> Parameters)
        {
            if (worldObject.HasComponent<PowerConsumptionComponent>())
            {
                Parameters["PowerConsumption"] = WikiFloat(worldObject.GetComponent<PowerConsumptionComponent>().BaseJoulesPerSecond);
            }
            if (worldObject.HasComponent<PowerGridComponent>())
            {
                var EnergyType = worldObject.GetComponent<PowerGridComponent>().EnergyType;
                if (EnergyType != null) { Parameters["PowerType"] = EnergyType.GetType().Name.AddSpacesBetweenCapitals(); }
            }
        }

        // Fuel: the tags it accepts ("Burnable Fuel"), its number of slots, and what it burns in joules per second
        private static void AddFuelParameters(WorldObject worldObject, Dictionary<string, string> Parameters)
        {
            if (worldObject.HasComponent<FuelSupplyComponent>())
            {
                var FuelSupplyComponent = worldObject.GetComponent<FuelSupplyComponent>();
                Parameters["FuelTags"] = string.Join(",", FuelSupplyComponent.FuelTags);
                Parameters["FuelSlots"] = FuelSupplyComponent.Inventory.Stacks.Count().ToString();
            }
            if (worldObject.HasComponent<FuelConsumptionComponent>())
            {
                Parameters["FuelConsumption"] = WikiFloat(worldObject.GetComponent<FuelConsumptionComponent>().JoulesPerSecond);
            }
        }

        // Room the object needs: its volume in blocks, and the lowest average tier of its materials
        private static void AddRoomParameters(WorldObject worldObject, Dictionary<string, string> Parameters)
        {
            var RoomVolume = worldObject.GetType().GetCustomAttribute<RequireRoomVolumeAttribute>(true);
            if (RoomVolume != null) { Parameters["RoomVolume"] = RoomVolume.Volume.ToString(); }

            var RoomTier = worldObject.GetType().GetCustomAttribute<RequireRoomMaterialTierAttribute>(true);
            if (RoomTier != null) { Parameters["RoomMaterialTier"] = WikiFloat(RoomTier.Tier); }
        }

        // Upgrade modules a crafting table accepts, and whether they leave the power it uses unchanged
        private static void AddModuleParameters(Item item, Dictionary<string, string> Parameters)
        {
            var PluginModules = ItemAttribute.Get<AllowPluginModulesAttribute>(item.Type);
            if (PluginModules != null)
            {
                List<string> ModuleNames = [];
                foreach (string tag in PluginModules.Tags ?? []) { ModuleNames.Add(tag); }
                foreach (Type module in PluginModules.ItemTypes ?? []) { ModuleNames.Add(Item.Get(module).DisplayName.NotTranslated); }
                Parameters["PluginModules"] = string.Join(",", ModuleNames);
            }
            if (item.Type.GetCustomAttribute<IgnorePowerModulesAttribute>(true) != null) { Parameters["IgnorePowerModules"] = "True"; }
        }

        // Recycler and Tool Bench: the share of the materials they recover (0.75 is 75 %)
        private static void AddRecyclingParameters(WorldObject worldObject, Dictionary<string, string> Parameters)
        {
            if (!worldObject.HasComponent<RecyclingComponent>()) { return; }
            Parameters["RecyclingEfficiency"] = WikiFloat(worldObject.GetComponent<RecyclingComponent>().Efficiency);
        }

        // Garbage sorters: the item they take, the materials they sort it into (the names are the keys of Recycling.json),
        // the share they recover and the skill they use
        private static void AddSortingParameters(WorldObject worldObject, Dictionary<string, string> Parameters)
        {
            if (!worldObject.HasComponent<SortingComponent>()) { return; }
            var SortingComponent = worldObject.GetComponent<SortingComponent>();

            var InputType = (Type)HiddenValue(SortingComponent, "inputType");
            var Targets = (IEnumerable<GarbageMaterial>)HiddenValue(SortingComponent, "targets");
            var Efficiency = (float)HiddenValue(SortingComponent, "Efficiency");
            Parameters["SortingInput"] = Item.Get(InputType).DisplayName.NotTranslated;
            Parameters["SortingTargets"] = string.Join(",", Targets.Select(material => material.GetType().Name.AddSpacesBetweenCapitals()));
            Parameters["SortingEfficiency"] = WikiFloat(Efficiency);

            var ProcessSkill = worldObject.GetType().GetCustomAttribute<ProcessSkillAttribute>(true);
            if (ProcessSkill != null) { Parameters["ProcessSkill"] = Item.Get(ProcessSkill.SkillType).DisplayName.NotTranslated; }
        }

        // Value that the game keeps private. If the game renames it, the error gives the name to look for
        private static object HiddenValue(object Source, string MemberName)
        {
            const BindingFlags AllMembers = BindingFlags.Instance | BindingFlags.Public | BindingFlags.NonPublic;
            Type SourceType = Source.GetType();
            object Value = SourceType.GetProperty(MemberName, AllMembers)?.GetValue(Source) ?? SourceType.GetField(MemberName, AllMembers)?.GetValue(Source);
            return Value ?? throw new Exception($"{SourceType.Name} has no value named {MemberName}");
        }
    }
}
