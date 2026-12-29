using Eco.Gameplay.Garbage;
using Eco.Gameplay.Systems;
using Eco.Shared.Utils;
using Newtonsoft.Json;
using System.Collections.Generic;

namespace Eco.Mods.EcoWikiDataExporter
{
	public partial class WikiData
    {
        // Materials found in the waste. The keys are the names used in the SalvageCost of Items.json, in the SortingTargets of WorldObjects.json,
        // and in the Name of the Garbages of Recipes.json
        private static SortedDictionary<string, GarbageMaterialData> GarbageMaterialDataList = new SortedDictionary<string, GarbageMaterialData>();

        public static void ExportGarbageMaterialData()
        {
            foreach (GarbageMaterial material in GarbageMaterial.All)
            {
                string MaterialName = material.GetType().Name.AddSpacesBetweenCapitals();
                if (!GarbageMaterialDataList.ContainsKey(MaterialName))
                {
                    GarbageMaterialData garbagematerialdata = new GarbageMaterialData
                    {
                        Item = MaterialItemName(material),
                        ItemID = material.OutputItemType?.Name ?? "",
                        Catalyst = material.Catalyst.HasValue ? ItemNameOf(material.Catalyst.Value.ItemType) : "",
                        Residue = MaterialItemName(GarbageMaterial.Get(GarbageMaterial.LossForm(material.GetType()))),
                        IsResidualSink = material.IsResidualSink
                    };

                    GarbageMaterialDataList.Add(MaterialName, garbagematerialdata);
                }
            }

            // writes to json file
            string CraftGarbageRatio = WikiFloat(BalanceConfig.Obj.CraftGarbageRatio); // a setting of the server: export with the default settings
            string jsonString = JsonConvert.SerializeObject(new { CraftGarbageRatio, materials = GarbageMaterialDataList }, Formatting.Indented);
            WriteDictionaryToJsonFile("GarbageMaterials", jsonString);
        }

        // Item that a material is sorted into: "Garbage" for the material Trash
        private static string MaterialItemName(GarbageMaterial material)
        {
            return material?.OutputItemType != null ? ItemNameOf(material.OutputItemType) : "";
        }
    }
}
