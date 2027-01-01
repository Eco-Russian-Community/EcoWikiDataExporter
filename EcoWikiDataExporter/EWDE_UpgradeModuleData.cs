using Eco.Gameplay.Bonuses;
using Eco.Gameplay.Items;
using Eco.Gameplay.Modules;
using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;

namespace Eco.Mods.EcoWikiDataExporter
{
	public partial class WikiData
    {
        // Upgrade modules of the crafting tables. The tables where they fit are the PluginModules of WorldObjects.json
        private static SortedDictionary<string, UpgradeModuleData> UpgradeModuleDataList = new SortedDictionary<string, UpgradeModuleData>();

        public static void ExportUpgradeModuleData()
        {
            foreach (PluginModule module in Item.AllItemsExceptHidden.OfType<PluginModule>())
            {
                UpgradeModuleData modulesdata = new UpgradeModuleData
                {
                    Skill = "",
                    RoomTierIncrease = WikiFloat(module.MaterialTierBump),
                    Changes = new SortedDictionary<string, string>()
                };

                foreach (Bonus bonus in module.Bonuses)
                {
                    CraftBonusCause cause = bonus.Causes.OfType<CraftBonusCause>().First();
                    Type skill = cause.SkillTypes?.FirstOrDefault();
                    if (skill != null) { modulesdata.Skill = Item.Get(skill).DisplayName.NotTranslated; }

                    // LaborCost and ResourceCost: -0.1 is 10 % less. CraftTime: the time is multiplied by this number
                    foreach (BonusEffect effect in bonus.Effects)
                    {
                        if (effect is BonusEffectAdditivePercent Added) { modulesdata.Changes[cause.Action.ToString()] = WikiFloat(Added.Percent); }
                        if (effect is BonusEffectMultiplicative Multiplied) { modulesdata.Changes[cause.Action.ToString()] = WikiFloat(Multiplied.Value); }
                    }
                }

                UpgradeModuleDataList.Add(module.DisplayName.NotTranslated, modulesdata);
            }

            // writes to json file
            string jsonString = JsonConvert.SerializeObject(new { modules = UpgradeModuleDataList }, Formatting.Indented);
            WriteDictionaryToJsonFile("UpgradeModules", jsonString);
        }
    }
}
