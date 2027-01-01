using Eco.Gameplay.Garbage;
using Eco.Gameplay.Items;
using Eco.Shared.Utils;
using Newtonsoft.Json;
using System.Collections.Generic;

namespace Eco.Mods.EcoWikiDataExporter
{
	public partial class WikiData
    {
        // Recycling: the materials found in the waste. The keys are the names used in the SalvageCost of Items.json, in the SortingTargets of WorldObjects.json,
        // and in the Name of the Garbages of Recipes.json
        private static SortedDictionary<string, GarbageMaterialData> RecyclingDataList = new SortedDictionary<string, GarbageMaterialData>();

        public static void ExportRecyclingData()
        {
            foreach (GarbageMaterial material in GarbageMaterial.All)
            {
                string MaterialName = material.GetType().Name.AddSpacesBetweenCapitals();
                if (!RecyclingDataList.ContainsKey(MaterialName))
                {
                    GarbageMaterialData garbagematerialdata = new GarbageMaterialData
                    {
                        Item = MaterialItemName(material),
                        ItemID = material.OutputItemType?.Name ?? "",
                        Catalyst = material.Catalyst.HasValue ? Item.Get(material.Catalyst.Value.ItemType).DisplayName.NotTranslated : "",
                        Residue = MaterialItemName(GarbageMaterial.Get(GarbageMaterial.LossForm(material.GetType()))),
                        IsResidualSink = material.IsResidualSink
                    };

                    RecyclingDataList.Add(MaterialName, garbagematerialdata);
                }
            }

            // writes to json file
            string jsonString = JsonConvert.SerializeObject(new { materials = RecyclingDataList }, Formatting.Indented);
            WriteDictionaryToJsonFile("Recycling", jsonString);
        }

        // Item that a material is sorted into: "Garbage" for the material Trash
        private static string MaterialItemName(GarbageMaterial material)
        {
            return material?.OutputItemType != null ? Item.Get(material.OutputItemType).DisplayName.NotTranslated : "";
        }
    }
}
