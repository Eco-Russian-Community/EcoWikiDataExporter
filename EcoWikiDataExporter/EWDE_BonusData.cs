using Eco.Gameplay.Bonuses;
using Eco.Gameplay.Items;
using Eco.Gameplay.Items.Recipes;
using Eco.Shared.Logging;
using System;
using System.Collections.Generic;
using System.Linq;

namespace Eco.Mods.EcoWikiDataExporter
{
	public partial class WikiData
    {
        // Word of the game for what a bonus changes. The other actions have no word of their own (Name is null in Talents.json),
        // and the description of the talent says what they do: PlantMaturity (Gentle Seeding) and AutoProcessLog (Loggers Luck)
        private static readonly Dictionary<BonusAction, string> BonusNames = new Dictionary<BonusAction, string>
        {
            { BonusAction.ResourceCost, "Ingredients" },
            { BonusAction.LaborCost, "Labor" },
            { BonusAction.CraftTime, "Craft time" },
            { BonusAction.Yield, "Yield" },
            { BonusAction.Power, "power consumption" },
            { BonusAction.Pollution, "Pollution" },
            { BonusAction.Durability, "Durability" },
            { BonusAction.Integrity, "Integrity" },
            { BonusAction.Unlock, "Unlocks" },
            { BonusAction.HarvestYield, "harvest yield" },
            { BonusAction.HarvestFreshness, "shelf life" },
            { BonusAction.FertilizerNutrient, "Nutrient" },
            { BonusAction.RepairPenalty, "max durability repair penalty" },
            { BonusAction.UseTool, "Damage" },
        };

        // What a talent changes, by how much, and for which items, tables or tags. Without any of them, the bonus is for the whole skill
        private static List<BonusData> GetBonuses(IEnumerable<Bonus> Bonuses, int MaxLevel)
        {
            List<BonusData> BonusList = [];
            foreach (Bonus bonus in Bonuses ?? [])
            {
                BonusAction Action = BonusActionOf(bonus);
                foreach (BonusEffect effect in bonus.Effects)
                {
                    // What is added to a tool is not always damage (Deadeye: the headshot multiplier). The description of these talents has the number
                    if (Action == BonusAction.UseTool && effect is BonusEffectAdditive) { continue; }

                    TranslateData Name = BonusNames.ContainsKey(Action) ? Localization(BonusNames[Action]) : null;
                    List<string> Values = BonusValues(effect, Action, MaxLevel);
                    if (Name == null && Values.Count == 0) { continue; }

                    BonusList.Add(new BonusData
                    {
                        Name = Name,
                        Values = Values,
                        Items = BonusItems(bonus),
                        Tables = BonusTables(bonus),
                        Tags = BonusTags(bonus)
                    });
                }
            }
            return BonusList;
        }

        // What the bonus changes: the labor, the craft time, the harvest yield...
        private static BonusAction BonusActionOf(Bonus bonus)
        {
            BonusAction Action = BonusAction.None;
            foreach (BonusCause cause in bonus.Causes)
            {
                if (cause is CraftBonusCause Craft) { Action = Craft.Action; }
                if (cause is HarvestBonusCause Harvest) { Action = Harvest.Action; }
                if (cause is ActionCause Other) { Action = Other.Action; }
            }
            return Action;
        }

        // Items that get the bonus: the product of a recipe, a plant that is harvested, or a tool
        private static List<string> BonusItems(Bonus bonus)
        {
            List<string> Items = [];
            foreach (BonusCause cause in bonus.Causes)
            {
                if (cause is CraftBonusCause Craft)
                {
                    foreach (Type recipe in Craft.Recipes ?? []) { Items.Add(RecipeManager.GetRecipeFamily(recipe).DefaultRecipe.Products.First().Item.DisplayName.NotTranslated); }
                }
                if (cause is HarvestBonusCause Harvest)
                {
                    foreach (Type item in Harvest.ItemTypes ?? []) { Items.Add(Item.Get(item).DisplayName.NotTranslated); }
                }
                if (cause is ToolBonusCause Tools)
                {
                    Items.AddRange(Item.AllItemsExceptHidden.Where(item => Tools.ToolTypes.Any(type => type.IsInstanceOfType(item))).Select(item => item.DisplayName.NotTranslated));
                }
            }
            return Items.Distinct().ToList();
        }

        // Crafting tables that get the bonus
        private static List<string> BonusTables(Bonus bonus)
        {
            List<string> Tables = [];
            foreach (CraftBonusCause cause in bonus.Causes.OfType<CraftBonusCause>())
            {
                foreach (Type table in cause.CraftStationTypes ?? []) { Tables.Add(Item.CreatingItem(table).DisplayName.NotTranslated); }
            }
            return Tables.Distinct().ToList();
        }

        // Tags of the items that get the bonus
        private static List<string> BonusTags(Bonus bonus)
        {
            List<string> Tags = [];
            foreach (BonusCause cause in bonus.Causes)
            {
                if (cause is CraftBonusCause Craft) { Tags.AddRange(Craft.ItemTags ?? []); }
                if (cause is HarvestBonusCause Harvest) { Tags.AddRange(Harvest.ItemTags ?? []); }
            }
            return Tags.Select(tag => TagManager.Tag(tag).DisplayName.NotTranslated).Distinct().ToList();
        }

        // The value of a bonus, with one value per level for a talent that has several (empty if there is only something to unlock)
        private static List<string> BonusValues(BonusEffect Effect, BonusAction Action, int MaxLevel)
        {
            List<string> Values = [];
            if (Effect is BonusEffectMultiplicative Multiplicative) { Values.Add(SignedPercent(Multiplicative.Value - 1)); }
            if (Effect is BonusEffectAdditivePercent AdditivePercent) { Values.Add(SignedPercent(AdditivePercent.Percent)); }
            if (Effect is BonusEffectChance Chance) { Values.Add(Percent(Chance.Chance) + "%"); }
            if (Effect is BonusEffectAdditive Additive)
            {
                // The maturity of a plant goes from 0 to 1
                if (Action == BonusAction.PlantMaturity) { Values.Add(SignedPercent(Additive.Value)); }
                else { Values.Add((Additive.Value > 0 ? "+" : "") + WikiFloat(Additive.Value)); }
            }
            if (Effect is BonusEffectCappedMultiplicative Capped)
            {
                for (int Level = 1; Level <= (Capped.ScalesWithTalentLevel ? MaxLevel : 1); Level++)
                {
                    float Value = 1 + (Capped.Value - 1) * Level;
                    // The Cap is the lowest value of a cost and the highest value of a gain. There is no limit if it is 1
                    if (Capped.Cap != 1 && Capped.Value < 1) { Value = Math.Max(Value, Capped.Cap); }
                    if (Capped.Cap != 1 && Capped.Value > 1) { Value = Math.Min(Value, Capped.Cap); }
                    Values.Add(SignedPercent(Value - 1));
                }
            }

            // Without this message, a kind of bonus that is new in the game would look like something to unlock
            if (Values.Count == 0 && Effect is not BonusEffectOverride) { Log.WriteWarningLineLoc($"EWDE_BonusData.cs does not read the values of {Effect.GetType().Name}"); }
            return Values;
        }

        // 0.2 is "+20%", -0.05 is "-5%"
        private static string SignedPercent(float Value)
        {
            return (Value > 0 ? "+" : "") + Percent(Value) + "%";
        }
    }
}
