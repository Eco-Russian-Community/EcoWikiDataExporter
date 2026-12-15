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
using Eco.ModKit.Internal;
using Eco.Mods.TechTree;
using Eco.Server;
using Eco.Shared;
using Eco.Shared.Icons;
using Eco.Shared.IoC;
using Eco.Shared.Localization;
using Eco.Shared.Logging;
using Eco.Shared.Networking;
using Eco.Shared.Utils;
using Eco.World.Blocks;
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
        // Dictionary for geology of biomes
        private static SortedDictionary<string, GeologyData> GeologyDataList = new SortedDictionary<string, GeologyData>();
        public static void ExportGeologyData()
		{

			PluginConfig<WorldSettings> config = new PluginConfig<WorldSettings>("WorldGenerator", true);
			WorldSettings worldSettings = config.Config;
			TerrainModule terrainModule = worldSettings.TerrainModule as TerrainModule;
            int BiomeLayerCount = 0;

            foreach (ITerrainModule module in terrainModule.Modules)
			{

				switch (module)
				{
					case BiomeTerrainModule biomeTerrainModule:
						{
                            string BiomeName = biomeTerrainModule.BiomeName;
                            
                            TerrainDepthModule terrainDepthModule = biomeTerrainModule.Module;
                            BiomeLayerCount = BiomeLayerCount + 1;
                            Log.WriteWarningLineLoc($"BiomeName: [{BiomeName}] # [{BiomeLayerCount}]");
                            int DepthRangeCount = 0;
                            foreach (BlockDepthRange blockDepthRange in terrainDepthModule.BlockDepthRanges)
							{
                                
                                DepthRangeCount = DepthRangeCount + 1;
                                string DepthRangeName = BiomeName + "Layer" + (BiomeLayerCount * 10000 + DepthRangeCount * 100).ToString();
                                Log.WriteWarningLineLoc($"BiomeblockDepthRange: [{DepthRangeName}] - [{blockDepthRange.Min}] - [{blockDepthRange.Max}] => [{blockDepthRange.BlockType.Type.Name}]");
                                SortedDictionary<string, GeologyLayerData> BiomeSubLayersList = new SortedDictionary<string, GeologyLayerData>();
                                int LayerCount = 0;

                                foreach (ITerrainModule subModule in blockDepthRange.SubModules)
								{
                                    
                                    LayerCount = LayerCount + 1;
                                    string BiomeSubLayerName = BiomeName + "SubLayer" + (BiomeLayerCount * 10000 + DepthRangeCount * 100 + LayerCount).ToString();
                                    Log.WriteWarningLineLoc($"BiomeLayer: [{BiomeSubLayerName}]");

                                    switch (subModule)
                                    {
                                        case StandardTerrainModule standardTerrainModule:
                                            {
                                                GeologyLayerData geologylayerdata = new GeologyLayerData
                                                {
                                                    LayerType = "Standard",
                                                    BlockType = standardTerrainModule.BlockType.ToString(),                                                    
                                                    DepthRangeMin = WikiFloat(standardTerrainModule.DepthRange.Min),
                                                    DepthRangeMax = WikiFloat(standardTerrainModule.DepthRange.Max),
                                                    PercentChance = Percent(standardTerrainModule.PercentChance),
                                                };
                                                Log.WriteWarningLineLoc($"Standard Layer Block: [{standardTerrainModule.BlockType.ToString()}]");
                                                BiomeSubLayersList.Add(BiomeSubLayerName, geologylayerdata);
                                            }
                                            break;
                                        case DepositTerrainModule depositTerrainModule:
                                            {
                                                GeologyLayerData geologylayerdata = new GeologyLayerData
                                                {
                                                    LayerType = "Deposit",
                                                    BlockType = depositTerrainModule.BlockType.ToString(),                                                   
                                                    DepthRangeMin = WikiFloat(depositTerrainModule.DepthRange.Min),
                                                    DepthRangeMax = WikiFloat(depositTerrainModule.DepthRange.Max),
                                                    PercentChance = Percent(depositTerrainModule.SpawnPercentChance),
                                                    DepositDepthRangeMin = WikiFloat(depositTerrainModule.DepositDepthRange.Min),
                                                    DepositDepthRangeMax = WikiFloat(depositTerrainModule.DepositDepthRange.Max),
                                                    BlocksCountRangeMin = WikiFloat(depositTerrainModule.BlocksCountRange.Min),
                                                    BlocksCountRangeMax = WikiFloat(depositTerrainModule.BlocksCountRange.Max),
                                                    SpawnAtLeastOne = depositTerrainModule.SpawnAtLeastOne,
                                                    DirectionWeights = depositTerrainModule.DirectionWeights,                                                   
                                                };
                                                Log.WriteWarningLineLoc($"Deposit Layer Block: [{depositTerrainModule.BlockType.ToString()}]");
                                                BiomeSubLayersList.Add(BiomeSubLayerName, geologylayerdata);
                                          
                                            }
                                            break;
                                        default: Log.WriteWarningLineLoc($"Unknown TerrainModule of type [{terrainModule.GetType()}]"); break;
                                    }
                                    
                                }

                                GeologyData geologydata = new GeologyData
                                {
                                    BlockType = blockDepthRange.BlockType.Type.Name,
                                    DepthRangeMin = WikiFloat(blockDepthRange.Min),
                                    DepthRangeMax = WikiFloat(blockDepthRange.Max),
                                    //BiomeLayer["NoiseFrequency"] = $"'{blockDepthRange.NoiseFrequency}'";
                                    SubLayers = BiomeSubLayersList,
                                    BiomeName = BiomeName,
                                };
                                GeologyDataList.Add(DepthRangeName, geologydata);
                            }
                        
                        }
						break;
					default: Log.WriteWarningLineLoc($"Unknown TerrainModule of type [{module.GetType()}]"); break;
				}
			}
            // writes to json file
            string GeologyDataListjsonString = JsonConvert.SerializeObject(new { geology = GeologyDataList }, Formatting.Indented);
            WriteDictionaryToJsonFile("Geology", GeologyDataListjsonString);

        }
	}
}
