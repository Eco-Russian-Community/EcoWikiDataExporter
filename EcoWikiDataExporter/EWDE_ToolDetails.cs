using Eco.Gameplay.Blocks;
using Eco.Gameplay.Items;
using Eco.Gameplay.Skills;
using Eco.Mods.TechTree;
using Eco.Shared.Utils;
using Eco.World.Blocks;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;

namespace Eco.Mods.EcoWikiDataExporter
{
	public partial class WikiData
    {
        // Durability and repair of a tool in Tools.json, and the values that only one kind of tool has
        private static void AddToolDetails(ToolItem tool, ToolData tooldata)
        {
            tooldata.MaxDurability = WikiFloat(tool.OriginalMaxDurability);
            tooldata.RepairItems = tool.AllRepairOptions.Select(repair => repair.Item != null ? repair.Item.DisplayName.NotTranslated : repair.Tag.DisplayName.NotTranslated).Distinct().ToList();

            // Skill and level needed to repair it, like the RequiredSkill of Recipes.json: "Blacksmith,0"
            RepairRequiresSkillAttribute RepairSkill = tool.SkillReqs?.FirstOrDefault();
            tooldata.RepairSkill = RepairSkill != null ? Item.Get(RepairSkill.SkillType).DisplayName.NotTranslated + "," + RepairSkill.Level : "";

            tooldata.Parameters = new Dictionary<string, string>();
            if (tool is HammerItem) { tooldata.Parameters["FillModes"] = string.Join(",", FillModes(tool)); }
            if (tool is BowItem bow) { tooldata.Parameters["ArrowSpeed"] = WikiFloat(bow.FireVelocity); }
            if (tool is DrillItem drill)
            {
                tooldata.Parameters["DrillDepth"] = drill.DrillDepth.ToString();
                tooldata.Parameters["DrillSpeed"] = WikiFloat(drill.ProspectSpeed);
            }
        }

        // Ways to place many blocks at once that a hammer of this tier has
        private static IEnumerable<string> FillModes(ToolItem hammer)
        {
            return typeof(BlockFill).DerivedTypes().Select(type => (BlockFill)Activator.CreateInstance(type)).Where(fill => fill.HammerTier <= hammer.Tier.GetBaseValue)
                .OrderBy(fill => fill.SortOrder).Select(fill => fill.DisplayName.NotTranslated);
        }

        // Share of its maximum durability that a tool loses each time it is repaired with this item: 0.06 is 6 %
        private static SortedDictionary<string, string> RepairMaterials()
        {
            var Materials = new SortedDictionary<string, string>();
            foreach (Item item in Item.AllItemsExceptHidden)
            {
                if (item is IRepairMaterial material) { Materials[item.DisplayName.NotTranslated] = WikiFloat(material.ReducesMaxDurabilityByPercent); }
            }
            return Materials;
        }

        // Hardness of the blocks that are mined with a pickaxe. The number of hits is the hardness divided by the damage of the pickaxe
        private static SortedDictionary<string, string> BlockHardness()
        {
            var Hardness = new SortedDictionary<string, string>();
            foreach (BlockItem item in Item.AllItemsExceptHidden.OfType<BlockItem>())
            {
                Minable minable = item.OriginType?.GetCustomAttribute<Minable>(true);
                bool IsBuilt = item.OriginType?.GetCustomAttribute<Constructed>(true) != null;
                if (minable != null && !IsBuilt) { Hardness[item.DisplayName.NotTranslated] = minable.Hardness.ToString(); }
            }
            return Hardness;
        }
    }
}
