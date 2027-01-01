using Eco.Core.Controller;
using Eco.Core.Items;
using Eco.Core.Plugins;
using Eco.Core.Plugins.Interfaces;
using Eco.Core.Utils;
using Eco.Gameplay.Blocks;
using Eco.Gameplay.Components;
using Eco.Gameplay.DynamicValues;
using Eco.Gameplay.Items;
using Eco.Gameplay.Objects;
using Eco.Gameplay.Players;
using Eco.Gameplay.Skills;
using Eco.Gameplay.Systems;
using Eco.Gameplay.Systems.Messaging.Chat;
using Eco.Gameplay.Systems.Messaging.Chat.Commands;
using Eco.Shared;
using Eco.Shared.Icons;
using Eco.Shared.IoC;
using Eco.Shared.Localization;
using Eco.Shared.Networking;
using Eco.Shared.Utils;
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
using System.Reflection;
using System.Reflection.Metadata;
using System.Reflection.PortableExecutable;
using System.Runtime.InteropServices;
using System.Runtime.Loader;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using System.Xml.Linq;
using static Eco.Mods.EcoWikiDataExporter.WikiData;

namespace Eco.Mods.EcoWikiDataExporter
{
	public partial class WikiData
    {
        private static Dictionary<string, SkillData> SkillDataList = new Dictionary<string, SkillData>();

        public static void ExportSkillData()
        {

            IEnumerable<Type> PlayerDefaultSkills = PlayerDefaults.GetDefaultSkills();

            foreach (var skill in Skill.AllSkills)
            {
                string SkillName = skill.DisplayName;
                if (!SkillDataList.ContainsKey(SkillName))
                {

                    SkillData skilldata = new SkillData
                    {
                        Name = Localization(skill.DisplayName),
                        Description = Localization(CleanText(skill.GetDescription.NotTranslated)),
                        MaxLevel = skill.MaxLevel,
                        SkillID = skill.Type.Name,
                        Tier = skill.Tier,
                        SpecialtyCost = skill.SpecialtyCost,
                        IsRoot = skill.IsRoot,
                        RootSkill = skill.RootSkillTree.StaticSkill.ToString(),
                        PlayerDefaultSkill = PlayerDefaultSkills.Contains(skill.Type),
                        Benefits = GetSkillBenefits(skill)
                    };

                    SkillDataList.Add(SkillName, skilldata);
                }
            }
            
            // writes to json file
            string jsonString = JsonConvert.SerializeObject(new { skills = SkillDataList }, Formatting.Indented);
            WriteDictionaryToJsonFile("Skills", jsonString);
        }

        // What the levels of a skill improve, with one value per level from level 1 (labor, calories, damage...)
        private static List<SkillBenefitData> GetSkillBenefits(Skill skill)
        {
            List<SkillBenefitData> BenefitList = [];
            var SkillBenefits = SkillModifiedValueManager.GetBenefitsFor(skill);
            if (SkillBenefits == null) { return BenefitList; }

            foreach (var (BenefitType, SkillValues) in SkillBenefits)
            {
                foreach (SkillModifiedValue SkillValue in SkillValues)
                {
                    string BenefitName = SkillValue.GetPropertyValueByName<string>("BenefitsDescription") ?? throw new Exception("SkillModifiedValue has no BenefitsDescription");
                    List<string> Values = LevelValues(SkillValue, skill.MaxLevel);

                    // One entry for all the items that get the same bonus
                    SkillBenefitData Benefit = BenefitList.Find(x => x.Name.English == BenefitName && x.Increases == SkillValue.Increases && x.Values.SequenceEqual(Values));
                    if (Benefit == null)
                    {
                        Benefit = new SkillBenefitData
                        {
                            Name = Localization(BenefitName),
                            Increases = SkillValue.Increases,
                            Values = Values,
                            Items = []
                        };
                        BenefitList.Add(Benefit);
                    }

                    // No item for the labor (all the recipes of the skill) and for the player (stomach capacity, carry weight...)
                    // The Tool Bench and the Grindstone are objects, the others are items
                    Item item = typeof(WorldObject).IsAssignableFrom(BenefitType) ? Item.CreatingItem(BenefitType) : Item.Get(BenefitType);
                    string ItemName = item?.DisplayName.NotTranslated ?? "";
                    if (ItemName != "" && !Benefit.Items.Contains(ItemName)) { Benefit.Items.Add(ItemName); }
                }
            }

            foreach (SkillBenefitData Benefit in BenefitList) { Benefit.Items.Sort(StringComparer.Ordinal); }
            return BenefitList.OrderBy(x => x.Name.English, StringComparer.Ordinal).ToList();
        }

        // The value of a benefit at each level, from level 1: "5%", "10%"...
        private static List<string> LevelValues(SkillModifiedValue SkillValue, int MaxLevel)
        {
            List<string> Values = [];
            for (int Level = 1; Level <= MaxLevel; Level++) { Values.Add(WikiNumberText(CleanText(SkillValue.BonusText(Level)))); }
            return Values;
        }

        // The game writes "1 000cal" or "0,25kg" with the number format of the computer: same text on every computer
        public static string WikiNumberText(string Text)
        {
            NumberFormatInfo Format = CultureInfo.CurrentCulture.NumberFormat;
            if (Format.NumberGroupSeparator != "") { Text = Text.Replace(Format.NumberGroupSeparator, ""); }
            return Text.Replace(Format.NumberDecimalSeparator, ".");
        }
    }
}
