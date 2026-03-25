-- ia_cider/init.lua
assert(ia_util.has_placeable_buckets_redo())
assert(ia_util.has_drinks_redo())
assert(ia_util.has_snowcone_redo())

local modname = core.get_current_modname() or 'ia_cider'
ia_cider           = {}
ia_cider.mod       = 'ia'
ia_cider.attr      = {
    alcohol  = modname..':alcohol',
    aw       = modname..':aw',
    gravity  = modname..':gravity',
    ph       = modname..':ph',
    salinity = modname..':salinity',
    vinegar  = modname..':vinegar',
}
ia_cider.chemistry = {
    -- Brandy: High alcohol, low water activity due to concentration.
    -- Self-preserving due to 40% ABV.
    brandy = {
        gravity  = 0.950, -- Ethanol is lighter than water
        alcohol  = 0.40,  -- 40% ABV
        vinegar  = 0.00,
        ph       = 5.0,
        aw       = 0.94,  -- High alcohol lowers water activity
	salinity = 0.00,
    },

    -- Distilled Vinegar: High acetic acid, very low pH.
    distilled_vinegar = {
        gravity  = 1.010,
        alcohol  = 0.00,
        vinegar  = 0.10,  -- 10% Acetic acid (concentrated)
        ph       = 2.4,
        aw       = 0.96,
	salinity = 0.00,
    },

    -- Fresh Fruit Juice (Drinks): High sugar (gravity), high water activity.
    -- Highly perishable; prime for fermentation.
    drinks = {
        gravity  = 1.050,
        alcohol  = 0.00,
        vinegar  = 0.00,
        ph       = 4.0,   -- Natural fruit acidity
        aw       = 0.98,  -- Nearly pure water availability
	salinity = 0.00,
    },

    -- Wort: Concentrated juice from the distillery (8:1 ratio).
    -- The high sugar content starts to lower water activity naturally.
    wort = {
        gravity  = 1.120, -- Significant sugar concentration
        alcohol  = 0.00,
        vinegar  = 0.00,
        ph       = 4.5,
        aw       = 0.92,  -- Reduced aw due to "sugar bonding"
	salinity = 0.00,
    },

    -- Crystallized Wort: The solid state.
    -- Lowest water activity; essentially shelf-stable sugar/molasses solids.
    crystal = {
        gravity  = 1.400, 
        alcohol  = 0.00,
        vinegar  = 0.00,
        ph       = 4.5,
        aw       = 0.75,  -- Below the threshold for most microbial growth
	salinity = 0.00,
    },

    -- Snowcone Syrup: Concentrated fruit sugar.
    -- Higher gravity and lower aw than the final served cone to keep it shelf-stable.
    snowcone = {
        gravity  = 1.100, -- Dense syrup
        alcohol  = 0.00,
        vinegar  = 0.00,
        ph       = 3.5,   -- Tart fruit acids
        aw       = 0.94,  -- Sugar-bonded water; fairly stable
	salinity = 0.00,
    },

    -- Standard Cider: Fermented juice.
    -- Lower gravity than juice because sugar turned into alcohol.
    cider = {
        gravity  = 1.005, -- "Dry" cider
        alcohol  = 0.06,  -- 6% ABV
        vinegar  = 0.01,  -- Trace vinegar
        ph       = 3.6,
        aw       = 0.97,
	salinity = 0.00,
    },

    -- Vinegar (Cider Vinegar): Alcohol has been converted to acetic acid.
    vinegar = {
        gravity  = 1.015,
        alcohol  = 0.005, -- Residual alcohol
        vinegar  = 0.05,  -- 5% Acetic acid
        ph       = 2.8,
        aw       = 0.98,
	salinity = 0.00,
    },

    -- Yogurt: Fermented dairy.
    -- Characterized by converted lactose (lower gravity) and high acidity.
    yogurt = {
        gravity  = 1.035, -- Heavier than water due to fats/proteins, but sugar is depleted
        alcohol  = 0.00,
        vinegar  = 0.06,  -- Using the vinegar slot to represent Lactic Acid concentration
        ph       = 4.4,   -- Standard yogurt pH (2.4 would be closer to lemon juice/stomach acid)
        aw       = 0.97,  -- High water activity; requires refrigeration/cold environments
	salinity = 0.00,
    },

}

local     molasses_jcu       = 'ia_sugar:jcu_molasses'
local     molasses_jbo       = 'ia_sugar:jbo_molasses'
local     molasses_jsb       = 'ia_sugar:jsb_molasses'
local     molasses_jbu       = 'ia_sugar:jbu_molasses'
local     molasses_jbw       = 'ia_sugar:jbw_molasses'
-- TODO molasses chem

--
--
--

local distillery_rat     = 8

--
--
--

local brandy_id      = 'brandy'
local brandy_jcu     = modname..':jcu_'             ..brandy_id
local brandy_jbo     = modname..':jbo_'             ..brandy_id
local brandy_jsb     = modname..':jsb_'             ..brandy_id
local brandy_jbu     = modname..':jbu_'             ..brandy_id
local brandy_jbw     = modname..':jbw_'             ..brandy_id
local brandy_source  = modname..':'                 ..brandy_id..'_source'
local brandy_flowing = modname..':'                 ..brandy_id..'_flowing'
assert(not core.registered_nodes[brandy_jcu])
assert(not core.registered_nodes[brandy_jbo])
assert(not core.registered_nodes[brandy_jsb])
assert(not core.registered_nodes[brandy_jbu])
assert(not core.registered_nodes[brandy_jbw])
assert(not core.registered_nodes[brandy_source])
assert(not core.registered_nodes[brandy_flowing])

local color              = '#000000' -- TODO
local alpha              = 120
local brandy_groups      = {                     -- groups
		    alcohol    = 3,
		    cider      = 1,
		    drink      = 1,
		    flammable  = 9,
		    --food_sugar = 1,
		    juice      = 1,
		    --wort       = 1,
	    }
placeable_buckets.register_liquid(
	    modname,              -- modname
	    color,                -- color
	    alpha - 50,           -- node_alpha
	    alpha,                -- alpha
	    brandy_id, -- item_id
	    "Brandy", -- name
	    brandy_groups,
	    'default:water_source', 'default:water_flowing',
	    brandy_jbu, brandy_jbw)
placeable_buckets.register_drink_vessels(
	    modname,              -- modname
	    color,                -- color
	    brandy_id,        -- item_id
	    "Brandy", -- name
	    brandy_groups,
	    1, 0,                 -- TODO
	    brandy_source, brandy_flowing,
	    brandy_jbu,    brandy_jbw)
assert(core.registered_nodes[brandy_jcu])
assert(core.registered_nodes[brandy_jbo])
assert(core.registered_nodes[brandy_jsb])
assert(core.registered_nodes[brandy_jbu])
assert(core.registered_nodes[brandy_jbw])
assert(core.registered_nodes[brandy_source])
assert(core.registered_nodes[brandy_flowing])

local brandy_jcu_def     = core.registered_nodes[brandy_jcu]
local brandy_jbo_def     = core.registered_nodes[brandy_jbo]
local brandy_jsb_def     = core.registered_nodes[brandy_jsb]
local brandy_jbu_def     = core.registered_nodes[brandy_jbu]
local brandy_jbw_def     = core.registered_nodes[brandy_jbw]
local brandy_source_def  = core.registered_nodes[brandy_source]
local brandy_flowing_def = core.registered_nodes[brandy_flowing]
core.override_item(brandy_jcu,     {
	_cider     = ia_cider.chemistry.brandy,
	groups     = ia_util.merge_groups(brandy_jcu_def.groups, { jcu_brandy=1, }),
})
core.override_item(brandy_jbo,     {
	_cider     = ia_cider.chemistry.brandy,
	groups     = ia_util.merge_groups(brandy_jbo_def.groups, { jbo_brandy=1, }),
})
core.override_item(brandy_jsb,     {
	_cider     = ia_cider.chemistry.brandy,
	groups     = ia_util.merge_groups(brandy_jsb_def.groups, { jsb_brandy=1, }),
})
core.override_item(brandy_jbu,     {
	_cider     = ia_cider.chemistry.brandy,
	groups     = ia_util.merge_groups(brandy_jbu_def.groups, { jbu_brandy=1, }),
})
core.override_item(brandy_jbw,     {
	_cider     = ia_cider.chemistry.brandy,
	groups     = ia_util.merge_groups(brandy_jbw_def.groups, { jbw_brandy=1, }),
})
core.override_item(brandy_source,  {
	_cider     = ia_cider.chemistry.brandy,
	groups     = ia_util.merge_groups(brandy_source_def.groups, { source_brandy=1, }),
})
core.override_item(brandy_flowing, {
	_cider     = ia_cider.chemistry.brandy,
	groups     = ia_util.merge_groups(brandy_flowing_def.groups, { flowing_brandy=1, }),
})

local brandy_jcu_def     = core.registered_nodes[brandy_jcu]
local brandy_jbo_def     = core.registered_nodes[brandy_jbo]
local brandy_jsb_def     = core.registered_nodes[brandy_jsb]
local brandy_jbu_def     = core.registered_nodes[brandy_jbu]
local brandy_jbw_def     = core.registered_nodes[brandy_jbw]
local brandy_source_def  = core.registered_nodes[brandy_source]
local brandy_flowing_def = core.registered_nodes[brandy_flowing]
--assert(drinks_jcu_def    .juice_type == brandy_jcu_def    .juice_type)
--assert(drinks_jbo_def    .juice_type == brandy_jbo_def    .juice_type)
--assert(drinks_jsb_def    .juice_type == brandy_jsb_def    .juice_type)
--assert(drinks_jbu_def    .juice_type == brandy_jbu_def    .juice_type)
--assert(drinks_jbw_def    .juice_type == brandy_jbw_def    .juice_type)
--assert(drinks_source_def .juice_type == brandy_source_def .juice_type)
--assert(drinks_flowing_def.juice_type == brandy_flowing_def.juice_type)

--ia_sugar.register_distillery_recipe(cider_jcu, distillery_rat, { brandy_jcu, }, 'vessels:drinking_glass', 15)
--ia_sugar.register_distillery_recipe(cider_jbo, distillery_rat, { brandy_jbo, }, 'vessels:glass_bottle',   15)
--ia_sugar.register_distillery_recipe(cider_jsb, distillery_rat, { brandy_jsb, }, 'vessels:steel_bottle',   15)
--ia_sugar.register_distillery_recipe(cider_jbu, distillery_rat, { brandy_jbu, }, 'bucket:bucket_empty',    15)
ia_sugar.register_distillery_recipe('group:jcu_cider', distillery_rat, { brandy_jcu, }, 'vessels:drinking_glass', 15)
ia_sugar.register_distillery_recipe('group:jbo_cider', distillery_rat, { brandy_jbo, }, 'vessels:glass_bottle',   15)
ia_sugar.register_distillery_recipe('group:jsb_cider', distillery_rat, { brandy_jsb, }, 'vessels:steel_bottle',   15)
ia_sugar.register_distillery_recipe('group:jbu_cider', distillery_rat, { brandy_jbu, }, 'bucket:bucket_empty',    15)

--
--
--

local distilled_vinegar_id      = 'distilled_vinegar'
local distilled_vinegar_jcu     = modname..':jcu_'             ..distilled_vinegar_id
local distilled_vinegar_jbo     = modname..':jbo_'             ..distilled_vinegar_id
local distilled_vinegar_jsb     = modname..':jsb_'             ..distilled_vinegar_id
local distilled_vinegar_jbu     = modname..':jbu_'             ..distilled_vinegar_id
local distilled_vinegar_jbw     = modname..':jbw_'             ..distilled_vinegar_id
local distilled_vinegar_source  = modname..':'                 ..distilled_vinegar_id..'_source'
local distilled_vinegar_flowing = modname..':'                 ..distilled_vinegar_id..'_flowing'
assert(not core.registered_nodes[distilled_vinegar_jcu])
assert(not core.registered_nodes[distilled_vinegar_jbo])
assert(not core.registered_nodes[distilled_vinegar_jsb])
assert(not core.registered_nodes[distilled_vinegar_jbu])
assert(not core.registered_nodes[distilled_vinegar_jbw])
assert(not core.registered_nodes[distilled_vinegar_source])
assert(not core.registered_nodes[distilled_vinegar_flowing])

local color              = '#000000' -- TODO
local alpha              = 120
local vinegar_groups     = {                     -- groups
		    --alcohol    = 3,
		    --cider      = 1,
		    drink      = 1,
		    flammable  = 1,
		    --food_sugar = 1,
		    --juice      = 1,
		    vinegar      = 3,
		    --wort       = 1,
	    }
placeable_buckets.register_liquid(
	    modname,              -- modname
	    color,                -- color
	    alpha - 50,           -- node_alpha
	    alpha,                -- alpha
	    distilled_vinegar_id, -- item_id
	    "Distilled Vinegar", -- name
	    vinegar_groups,
	    'default:water_source', 'default:water_flowing',
	    distilled_vinegar_jbu, distilled_vinegar_jbw)
placeable_buckets.register_drink_vessels(
	    modname,              -- modname
	    color,                -- color
	    distilled_vinegar_id,        -- item_id
	    "Distilled Vinegar", -- name
	    vinegar_groups,
	    1, 0,                 -- TODO
	    distilled_vinegar_source, distilled_vinegar_flowing,
	    distilled_vinegar_jbu,    distilled_vinegar_jbw)
assert(core.registered_nodes[distilled_vinegar_jcu])
assert(core.registered_nodes[distilled_vinegar_jbo])
assert(core.registered_nodes[distilled_vinegar_jsb])
assert(core.registered_nodes[distilled_vinegar_jbu])
assert(core.registered_nodes[distilled_vinegar_jbw])
assert(core.registered_nodes[distilled_vinegar_source])
assert(core.registered_nodes[distilled_vinegar_flowing])

local distilled_vinegar_jcu_def     = core.registered_nodes[distilled_vinegar_jcu]
local distilled_vinegar_jbo_def     = core.registered_nodes[distilled_vinegar_jbo]
local distilled_vinegar_jsb_def     = core.registered_nodes[distilled_vinegar_jsb]
local distilled_vinegar_jbu_def     = core.registered_nodes[distilled_vinegar_jbu]
local distilled_vinegar_jbw_def     = core.registered_nodes[distilled_vinegar_jbw]
local distilled_vinegar_source_def  = core.registered_nodes[distilled_vinegar_source]
local distilled_vinegar_flowing_def = core.registered_nodes[distilled_vinegar_flowing]
core.override_item(distilled_vinegar_jcu,     {
	_cider     = ia_cider.chemistry.distilled_vinegar,
	groups     = ia_util.merge_groups(distilled_vinegar_jcu_def.groups, { jcu_distilled_vinegar=1, }),
})
core.override_item(distilled_vinegar_jbo,     {
	_cider     = ia_cider.chemistry.distilled_vinegar,
	groups     = ia_util.merge_groups(distilled_vinegar_jbo_def.groups, { jbo_distilled_vinegar=1, }),
})
core.override_item(distilled_vinegar_jsb,     {
	_cider     = ia_cider.chemistry.distilled_vinegar,
	groups     = ia_util.merge_groups(distilled_vinegar_jsb_def.groups, { jsb_distilled_vinegar=1, }),
})
core.override_item(distilled_vinegar_jbu,     {
	_cider     = ia_cider.chemistry.distilled_vinegar,
	groups     = ia_util.merge_groups(distilled_vinegar_jbu_def.groups, { jbu_distilled_vinegar=1, }),
})
core.override_item(distilled_vinegar_jbw,     {
	_cider     = ia_cider.chemistry.distilled_vinegar,
	groups     = ia_util.merge_groups(distilled_vinegar_jbw_def.groups, { jbw_distilled_vinegar=1, }),
})
core.override_item(distilled_vinegar_source,  {
	_cider     = ia_cider.chemistry.distilled_vinegar,
	groups     = ia_util.merge_groups(distilled_vinegar_source_def.groups, { source_distilled_vinegar=1, }),
})
core.override_item(distilled_vinegar_flowing, {
	_cider     = ia_cider.chemistry.distilled_vinegar,
	groups     = ia_util.merge_groups(distilled_vinegar_flowing_def.groups, { flowing_distilled_vinegar=1, }),
})

local distilled_vinegar_jcu_def     = core.registered_nodes[distilled_vinegar_jcu]
local distilled_vinegar_jbo_def     = core.registered_nodes[distilled_vinegar_jbo]
local distilled_vinegar_jsb_def     = core.registered_nodes[distilled_vinegar_jsb]
local distilled_vinegar_jbu_def     = core.registered_nodes[distilled_vinegar_jbu]
local distilled_vinegar_jbw_def     = core.registered_nodes[distilled_vinegar_jbw]
local distilled_vinegar_source_def  = core.registered_nodes[distilled_vinegar_source]
local distilled_vinegar_flowing_def = core.registered_nodes[distilled_vinegar_flowing]
--assert(drinks_jcu_def    .juice_type == distilled_vinegar_jcu_def    .juice_type)
--assert(drinks_jbo_def    .juice_type == distilled_vinegar_jbo_def    .juice_type)
--assert(drinks_jsb_def    .juice_type == distilled_vinegar_jsb_def    .juice_type)
--assert(drinks_jbu_def    .juice_type == distilled_vinegar_jbu_def    .juice_type)
--assert(drinks_jbw_def    .juice_type == distilled_vinegar_jbw_def    .juice_type)
--assert(drinks_source_def .juice_type == distilled_vinegar_source_def .juice_type)
--assert(drinks_flowing_def.juice_type == distilled_vinegar_flowing_def.juice_type)

--ia_sugar.register_distillery_recipe(vinegar_jcu, distillery_rat, { distilled_vinegar_jcu, }, 'vessels:drinking_glass', 15)
--ia_sugar.register_distillery_recipe(vinegar_jbo, distillery_rat, { distilled_vinegar_jbo, }, 'vessels:glass_bottle',   15)
--ia_sugar.register_distillery_recipe(vinegar_jsb, distillery_rat, { distilled_vinegar_jsb, }, 'vessels:steel_bottle',   15)
--ia_sugar.register_distillery_recipe(vinegar_jbu, distillery_rat, { distilled_vinegar_jbu, }, 'bucket:bucket_empty',    15)
ia_sugar.register_distillery_recipe('group:jcu_vinegar', distillery_rat, { distilled_vinegar_jcu, }, 'vessels:drinking_glass', 15)
ia_sugar.register_distillery_recipe('group:jbo_vinegar', distillery_rat, { distilled_vinegar_jbo, }, 'vessels:glass_bottle',   15)
ia_sugar.register_distillery_recipe('group:jsb_vinegar', distillery_rat, { distilled_vinegar_jsb, }, 'vessels:steel_bottle',   15)
ia_sugar.register_distillery_recipe('group:jbu_vinegar', distillery_rat, { distilled_vinegar_jbu, }, 'bucket:bucket_empty',    15)

--
--
--

local milk_id        = 'milk'
local milk_jcu       = 'pooper:jcu_'                ..milk_id
local milk_jbo       = 'pooper:jbo_'                ..milk_id
local milk_jsb       = 'pooper:jsb_'                ..milk_id
local milk_jbu       = 'pooper:bucket_'             ..milk_id
local milk_jbw       = 'pooper:bucket_wood_'        ..milk_id
local milk_source    = 'pooper:'                    ..milk_id..'_source'
local milk_flowing   = 'pooper:'                    ..milk_id..'_flowing'

local yogurt_id      = 'yogurt'
local yogurt_jcu     = modname..':jcu_'             ..yogurt_id
local yogurt_jbo     = modname..':jbo_'             ..yogurt_id
local yogurt_jsb     = modname..':jsb_'             ..yogurt_id
local yogurt_jbu     = modname..':jbu_'             ..yogurt_id
local yogurt_jbw     = modname..':jbw_'             ..yogurt_id
local yogurt_source  = modname..':'                 ..yogurt_id..'_source'
local yogurt_flowing = modname..':'                 ..yogurt_id..'_flowing'

core.override_item(milk_jcu,     { fermented_juice = yogurt_jcu,     })
core.override_item(milk_jbo,     { fermented_juice = yogurt_jbo,     })
core.override_item(milk_jsb,     { fermented_juice = yogurt_jsb,     })
core.override_item(milk_jbu,     { fermented_juice = yogurt_jbu,     })
core.override_item(milk_jbw,     { fermented_juice = yogurt_jbw,     })
core.override_item(milk_source,  { fermented_juice = yogurt_source,  })
core.override_item(milk_flowing, { fermented_juice = yogurt_flowing, })

assert(not core.registered_nodes[yogurt_jcu])
assert(not core.registered_nodes[yogurt_jbo])
assert(not core.registered_nodes[yogurt_jsb])
assert(not core.registered_nodes[yogurt_jbu])
assert(not core.registered_nodes[yogurt_jbw])
assert(not core.registered_nodes[yogurt_source])
assert(not core.registered_nodes[yogurt_flowing])

local color              = '#000000' -- TODO
local alpha              = 120
local yogurt_groups      = {                     -- groups
		    --alcohol    = 3,
		    --cider      = 1,
		    drink      = 1,
		    flammable  = 1,
		    --food_sugar = 1,
		    --juice      = 1,
		    --milk       = 1,
		    yogurt       = 1,
		    --wort       = 1,
	    }
placeable_buckets.register_liquid(
	    modname,              -- modname
	    color,                -- color
	    alpha - 50,           -- node_alpha
	    alpha,                -- alpha
	    yogurt_id, -- item_id
	    "Yogurt", -- name
	    yogurt_groups,
	    'default:water_source', 'default:water_flowing',
	    yogurt_jbu, yogurt_jbw)
placeable_buckets.register_drink_vessels(
	    modname,              -- modname
	    color,                -- color
	    yogurt_id,        -- item_id
	    "Yogurt", -- name
	    yogurt_groups,
	    1, 0,                 -- TODO
	    yogurt_source, yogurt_flowing,
	    yogurt_jbu,    yogurt_jbw)
assert(core.registered_nodes[yogurt_jcu])
assert(core.registered_nodes[yogurt_jbo])
assert(core.registered_nodes[yogurt_jsb])
assert(core.registered_nodes[yogurt_jbu])
assert(core.registered_nodes[yogurt_jbw])
assert(core.registered_nodes[yogurt_source])
assert(core.registered_nodes[yogurt_flowing])

local yogurt_jcu_def     = core.registered_nodes[yogurt_jcu]
local yogurt_jbo_def     = core.registered_nodes[yogurt_jbo]
local yogurt_jsb_def     = core.registered_nodes[yogurt_jsb]
local yogurt_jbu_def     = core.registered_nodes[yogurt_jbu]
local yogurt_jbw_def     = core.registered_nodes[yogurt_jbw]
local yogurt_source_def  = core.registered_nodes[yogurt_source]
local yogurt_flowing_def = core.registered_nodes[yogurt_flowing]
core.override_item(yogurt_jcu,     {
	_cider     = ia_cider.chemistry.yogurt,
	groups     = ia_util.merge_groups(yogurt_jcu_def.groups, { jcu_yogurt=1, }),
})
core.override_item(yogurt_jbo,     {
	_cider     = ia_cider.chemistry.yogurt,
	groups     = ia_util.merge_groups(yogurt_jbo_def.groups, { jbo_yogurt=1, }),
})
core.override_item(yogurt_jsb,     {
	_cider     = ia_cider.chemistry.yogurt,
	groups     = ia_util.merge_groups(yogurt_jsb_def.groups, { jsb_yogurt=1, }),
})
core.override_item(yogurt_jbu,     {
	_cider     = ia_cider.chemistry.yogurt,
	groups     = ia_util.merge_groups(yogurt_jbu_def.groups, { jbu_yogurt=1, }),
})
core.override_item(yogurt_jbw,     {
	_cider     = ia_cider.chemistry.yogurt,
	groups     = ia_util.merge_groups(yogurt_jbw_def.groups, { jbw_yogurt=1, }),
})
core.override_item(yogurt_source,  {
	_cider     = ia_cider.chemistry.yogurt,
	groups     = ia_util.merge_groups(yogurt_source_def.groups, { source_yogurt=1, }),
})
core.override_item(yogurt_flowing, {
	_cider     = ia_cider.chemistry.yogurt,
	groups     = ia_util.merge_groups(yogurt_flowing_def.groups, { flowing_yogurt=1, }),
})

local yogurt_jcu_def     = core.registered_nodes[yogurt_jcu]
local yogurt_jbo_def     = core.registered_nodes[yogurt_jbo]
local yogurt_jsb_def     = core.registered_nodes[yogurt_jsb]
local yogurt_jbu_def     = core.registered_nodes[yogurt_jbu]
local yogurt_jbw_def     = core.registered_nodes[yogurt_jbw]
local yogurt_source_def  = core.registered_nodes[yogurt_source]
local yogurt_flowing_def = core.registered_nodes[yogurt_flowing]
--assert(drinks_jcu_def    .juice_type == yogurt_jcu_def    .juice_type)
--assert(drinks_jbo_def    .juice_type == yogurt_jbo_def    .juice_type)
--assert(drinks_jsb_def    .juice_type == yogurt_jsb_def    .juice_type)
--assert(drinks_jbu_def    .juice_type == yogurt_jbu_def    .juice_type)
--assert(drinks_jbw_def    .juice_type == yogurt_jbw_def    .juice_type)
--assert(drinks_source_def .juice_type == yogurt_source_def .juice_type)
--assert(drinks_flowing_def.juice_type == yogurt_flowing_def.juice_type)

--
--
--

for i in ipairs(drinks.drink_table) do
    local id    = drinks.drink_table[i][1] -- e.g., "apple"
    assert(id ~= nil)
    local craft = drinks.drink_table[i][2] -- e.g., "Apple"
    assert(craft ~= nil)
    local color = drinks.drink_table[i][3]
    assert(color ~= nil)

    local drinks_jcu         = 'drinks:jcu_'                ..id
    local drinks_jbo         = 'drinks:jbo_'                ..id
    local drinks_jsb         = 'drinks:jsb_'                ..id
    local drinks_jbu         = 'drinks:jbu_'                ..id
    local drinks_jbw         = 'drinks:jbw_'                ..id
    local drinks_source      = 'drinks:'                    ..id        ..'_source'
    local drinks_flowing     = 'drinks:'                    ..id        ..'_flowing'

    local wort_id            = id..'_wort'
    local wort_jcu           = 'ia_sugar:jcu_'              ..wort_id
    local wort_jbo           = 'ia_sugar:jbo_'              ..wort_id
    local wort_jsb           = 'ia_sugar:jsb_'              ..wort_id
    local wort_jbu           = 'ia_sugar:jbu_'              ..wort_id
    local wort_jbw           = 'ia_sugar:jbw_'              ..wort_id
    local wort_source        = 'ia_sugar:'                  ..wort_id   ..'_source'
    local wort_flowing       = 'ia_sugar:'                  ..wort_id   ..'_flowing'

    local crystal_jcu        = wort_jcu..'_crystalized'
    local crystal_jbo        = wort_jbo..'_crystalized'
    local crystal_jsb        = wort_jsb..'_crystalized'
    local crystal_jbu        = wort_jbu..'_crystalized'
    local crystal_jbw        = wort_jbw..'_crystalized'
    -- TODO crystalized wort nodes
    
    local snowcone_jcu       = 'snowcone:jcu_'              ..id
    local snowcone_jbo       = 'snowcone:jbo_'              ..id
    local snowcone_jsb       = 'snowcone:jsb_'              ..id
    local snowcone_jbu       = 'snowcone:bucket_syrup_'     ..id
    local snowcone_jbw       = 'snowcone:bucket_wood_syrup_'..id
    local snowcone_source    = 'snowcone:'                  ..id        ..'_source'
    local snowcone_flowing   = 'snowcone:'                  ..id        ..'_flowing'

    local cider_id           = id..'_cider'
    local cider_jcu          = modname..':jcu_'             ..cider_id
    local cider_jbo          = modname..':jbo_'             ..cider_id
    local cider_jsb          = modname..':jsb_'             ..cider_id
    local cider_jbu          = modname..':jbu_'             ..cider_id
    local cider_jbw          = modname..':jbw_'             ..cider_id
    local cider_source       = modname..':'                 ..cider_id  ..'_source'
    local cider_flowing      = modname..':'                 ..cider_id  ..'_flowing'

    local vinegar_id         = id..'_vinegar'
    local vinegar_jcu        = modname..':jcu_'             ..vinegar_id
    local vinegar_jbo        = modname..':jbo_'             ..vinegar_id
    local vinegar_jsb        = modname..':jsb_'             ..vinegar_id
    local vinegar_jbu        = modname..':jbu_'             ..vinegar_id
    local vinegar_jbw        = modname..':jbw_'             ..vinegar_id
    local vinegar_source     = modname..':'                 ..vinegar_id..'_source'
    local vinegar_flowing    = modname..':'                 ..vinegar_id..'_flowing'

    assert(core.get_item_group(drinks_jcu,     'juice') > 0)
    assert(core.get_item_group(drinks_jbo,     'juice') > 0)
    assert(core.get_item_group(drinks_jsb,     'juice') > 0)
    assert(core.get_item_group(drinks_jbu,     'juice') > 0)
    assert(core.get_item_group(drinks_jbw,     'juice') > 0)
    assert(core.get_item_group(drinks_source,  'juice') > 0)
    assert(core.get_item_group(drinks_flowing, 'juice') > 0)

    core.override_item(drinks_jcu,       {
	    _cider          = ia_cider.chemistry.drinks,
	    fermented_juice = cider_jcu,
    })
    core.override_item(drinks_jbo,       {
	    _cider          = ia_cider.chemistry.drinks,
	    fermented_juice = cider_jbo,
    })
    core.override_item(drinks_jsb,       {
	    _cider          = ia_cider.chemistry.drinks,
	    fermented_juice = cider_jsb,
    })
    core.override_item(drinks_jbu,       {
	    _cider          = ia_cider.chemistry.drinks,
	    fermented_juice = cider_jbu,
    })
    core.override_item(drinks_jbw,       {
	    _cider          = ia_cider.chemistry.drinks,
	    fermented_juice = cider_jbw,
    })
    core.override_item(drinks_source,    {
	    _cider          = ia_cider.chemistry.drinks,
	    fermented_juice = cider_source,
    })
    core.override_item(drinks_flowing,   {
	    _cider          = ia_cider.chemistry.drinks,
	    fermented_juice = cider_flowing,
    })
    
    local drinks_jcu_def     = core.registered_nodes[drinks_jcu]
    local drinks_jbo_def     = core.registered_nodes[drinks_jbo]
    local drinks_jsb_def     = core.registered_nodes[drinks_jsb]
    local drinks_jbu_def     = core.registered_nodes[drinks_jbu]
    local drinks_jbw_def     = core.registered_nodes[drinks_jbw]
    local drinks_source_def  = core.registered_nodes[drinks_source]
    local drinks_flowing_def = core.registered_nodes[drinks_flowing]
    assert(drinks_jcu_def    .juice_type == craft)
    assert(drinks_jbo_def    .juice_type == craft)
    assert(drinks_jsb_def    .juice_type == craft)
    assert(drinks_jbu_def    .juice_type == craft)
    assert(drinks_jbw_def    .juice_type == craft)
    assert(drinks_source_def .juice_type == craft)
    assert(drinks_flowing_def.juice_type == craft)

    --
    --
    --
    
    assert(core.get_item_group(wort_jcu,     'wort') > 0)
    assert(core.get_item_group(wort_jbo,     'wort') > 0)
    assert(core.get_item_group(wort_jsb,     'wort') > 0)
    assert(core.get_item_group(wort_jbu,     'wort') > 0)
    assert(core.get_item_group(wort_jbw,     'wort') > 0)
    assert(core.get_item_group(wort_source,  'wort') > 0)
    assert(core.get_item_group(wort_flowing, 'wort') > 0)

    core.override_item(wort_jcu,         { _cider = ia_cider.chemistry.wort, })
    core.override_item(wort_jbo,         { _cider = ia_cider.chemistry.wort, })
    core.override_item(wort_jsb,         { _cider = ia_cider.chemistry.wort, })
    core.override_item(wort_jbu,         { _cider = ia_cider.chemistry.wort, })
    core.override_item(wort_jbw,         { _cider = ia_cider.chemistry.wort, })
    core.override_item(wort_source,      { _cider = ia_cider.chemistry.wort, })
    core.override_item(wort_flowing,     { _cider = ia_cider.chemistry.wort, })

    local wort_jcu_def       = core.registered_nodes[wort_jcu]
    local wort_jbo_def       = core.registered_nodes[wort_jbo]
    local wort_jsb_def       = core.registered_nodes[wort_jsb]
    local wort_jbu_def       = core.registered_nodes[wort_jbu]
    local wort_jbw_def       = core.registered_nodes[wort_jbw]
    local wort_source_def    = core.registered_nodes[wort_source]
    local wort_flowing_def   = core.registered_nodes[wort_flowing]
    assert(wort_jcu_def      .juice_type == craft)
    assert(drinks_jcu_def    .juice_type == wort_jcu_def    .juice_type)
    assert(drinks_jbo_def    .juice_type == wort_jbo_def    .juice_type)
    assert(drinks_jsb_def    .juice_type == wort_jsb_def    .juice_type)
    assert(drinks_jbu_def    .juice_type == wort_jbu_def    .juice_type)
    assert(drinks_jbw_def    .juice_type == wort_jbw_def    .juice_type)
    assert(drinks_source_def .juice_type == wort_source_def .juice_type)
    assert(drinks_flowing_def.juice_type == wort_flowing_def.juice_type)

    --
    --
    --
    
    assert(core.get_item_group(crystal_jcu,     'wort') > 0)
    assert(core.get_item_group(crystal_jbo,     'wort') > 0)
    assert(core.get_item_group(crystal_jsb,     'wort') > 0)
    assert(core.get_item_group(crystal_jbu,     'wort') > 0)
    assert(core.get_item_group(crystal_jbw,     'wort') > 0)

    core.override_item(crystal_jcu,      { _cider = ia_cider.chemistry.crystal, })
    core.override_item(crystal_jbo,      { _cider = ia_cider.chemistry.crystal, })
    core.override_item(crystal_jsb,      { _cider = ia_cider.chemistry.crystal, })
    core.override_item(crystal_jbu,      { _cider = ia_cider.chemistry.crystal, })
    core.override_item(crystal_jbw,      { _cider = ia_cider.chemistry.crystal, })
    -- TODO crystalized wort nodes

    local crystal_jcu_def    = core.registered_nodes[crystal_jcu]
    local crystal_jbo_def    = core.registered_nodes[crystal_jbo]
    local crystal_jsb_def    = core.registered_nodes[crystal_jsb]
    local crystal_jbu_def    = core.registered_nodes[crystal_jbu]
    local crystal_jbw_def    = core.registered_nodes[crystal_jbw]
    assert(crystal_jcu_def   .juice_type == craft)
    assert(drinks_jcu_def    .juice_type == crystal_jcu_def    .juice_type)
    assert(drinks_jbo_def    .juice_type == crystal_jbo_def    .juice_type)
    assert(drinks_jsb_def    .juice_type == crystal_jsb_def    .juice_type)
    assert(drinks_jbu_def    .juice_type == crystal_jbu_def    .juice_type)
    assert(drinks_jbw_def    .juice_type == crystal_jbw_def    .juice_type)
    -- TODO crystalized wort nodes

    local oleo               = 'ia_sugar:oleo_saccarum_'    ..id

    local oleo_def           = core.registered_items[oleo]
    assert(oleo_def           ~= nil)
    assert(drinks_jcu_def    .juice_type == oleo_def            .juice_type)

    --
    --
    --
    
    assert(core.get_item_group(snowcone_jcu,     'syrup') > 0)
    assert(core.get_item_group(snowcone_jbo,     'syrup') > 0)
    assert(core.get_item_group(snowcone_jsb,     'syrup') > 0)
    assert(core.get_item_group(snowcone_jbu,     'syrup') > 0)
    assert(core.get_item_group(snowcone_jbw,     'syrup') > 0)
    assert(core.get_item_group(snowcone_source,  'syrup') > 0)
    assert(core.get_item_group(snowcone_flowing, 'syrup') > 0)

    core.override_item(snowcone_jcu,     {
	    _cider          = ia_cider.chemistry.snowcone,
	    fermented_juice = cider_jcu,
    })
    core.override_item(snowcone_jbo,     {
	    _cider          = ia_cider.chemistry.snowcone,
	    fermented_juice = cider_jbo,
    })
    core.override_item(snowcone_jsb,     {
	    _cider          = ia_cider.chemistry.snowcone,
	    fermented_juice = cider_jsb,
    })
    core.override_item(snowcone_jbu,     {
	    _cider          = ia_cider.chemistry.snowcone,
	    fermented_juice = cider_jbu,
    })
    core.override_item(snowcone_jbw,     {
	    _cider          = ia_cider.chemistry.snowcone,
	    fermented_juice = cider_jbw,
    })
    core.override_item(snowcone_source,  {
	    _cider          = ia_cider.chemistry.snowcone,
	    fermented_juice = cider_source,
    })
    core.override_item(snowcone_flowing, {
	    _cider          = ia_cider.chemistry.snowcone,
	    fermented_juice = cider_flowing,
    })

    local snowcone_jcu_def     = core.registered_nodes[snowcone_jcu]
    local snowcone_jbo_def     = core.registered_nodes[snowcone_jbo]
    local snowcone_jsb_def     = core.registered_nodes[snowcone_jsb]
    local snowcone_jbu_def     = core.registered_nodes[snowcone_jbu]
    local snowcone_jbw_def     = core.registered_nodes[snowcone_jbw]
    local snowcone_source_def  = core.registered_nodes[snowcone_source]
    local snowcone_flowing_def = core.registered_nodes[snowcone_flowing]
    assert(snowcone_jcu_def  .juice_type == craft)
    assert(drinks_jcu_def    .juice_type == snowcone_jcu_def    .juice_type)
    assert(drinks_jbo_def    .juice_type == snowcone_jbo_def    .juice_type)
    assert(drinks_jsb_def    .juice_type == snowcone_jsb_def    .juice_type)
    assert(drinks_jbu_def    .juice_type == snowcone_jbu_def    .juice_type)
    assert(drinks_jbw_def    .juice_type == snowcone_jbw_def    .juice_type)
    assert(drinks_source_def .juice_type == snowcone_source_def .juice_type)
    assert(drinks_flowing_def.juice_type == snowcone_flowing_def.juice_type)

    --
    --
    --


    assert(not core.registered_nodes[cider_jcu])
    assert(not core.registered_nodes[cider_jbo])
    assert(not core.registered_nodes[cider_jsb])
    assert(not core.registered_nodes[cider_jbu])
    assert(not core.registered_nodes[cider_jbw])
    assert(not core.registered_nodes[cider_source])
    assert(not core.registered_nodes[cider_flowing])

    local cider_groups = {                -- groups
		    alcohol    = 1,
		    cider      = 1,
		    drink      = 1,
		    flammable  = 2,
		    --food_sugar = 1,
		    juice      = 1,
		    --wort       = 1,
	    }
    placeable_buckets.register_liquid(
	    modname,         -- modname
	    color,           -- color
	    alpha - 50,      -- node_alpha
	    alpha,           -- alpha
	    id   ..'_cider', -- item_id
	    craft.." Cider", -- name
	    cider_groups,
	    'default:water_source', 'default:water_flowing',
	    cider_jbu, cider_jbw)
    placeable_buckets.register_drink_vessels(
	    modname,         -- modname
	    color,           -- color
	    cider_id,        -- item_id
	    craft.." Cider", -- name
	    cider_groups,
	    1, 0,            -- TODO
	    cider_source, cider_flowing,
	    cider_jbu,    cider_jbw)
    assert(core.registered_nodes[cider_jcu])
    assert(core.registered_nodes[cider_jbo])
    assert(core.registered_nodes[cider_jsb])
    assert(core.registered_nodes[cider_jbu])
    assert(core.registered_nodes[cider_jbw])
    assert(core.registered_nodes[cider_source])
    assert(core.registered_nodes[cider_flowing])
    assert(core.get_item_group(cider_jcu,     'cider') > 0)
    assert(core.get_item_group(cider_jbo,     'cider') > 0)
    assert(core.get_item_group(cider_jsb,     'cider') > 0)
    assert(core.get_item_group(cider_jbu,     'cider') > 0)
    assert(core.get_item_group(cider_jbw,     'cider') > 0)
    assert(core.get_item_group(cider_source,  'cider') > 0)
    assert(core.get_item_group(cider_flowing, 'cider') > 0)

    -- TODO vessel group types for distillery recipes
    local cider_jcu_def     = core.registered_nodes[cider_jcu]
    local cider_jbo_def     = core.registered_nodes[cider_jbo]
    local cider_jsb_def     = core.registered_nodes[cider_jsb]
    local cider_jbu_def     = core.registered_nodes[cider_jbu]
    local cider_jbw_def     = core.registered_nodes[cider_jbw]
    local cider_source_def  = core.registered_nodes[cider_source]
    local cider_flowing_def = core.registered_nodes[cider_flowing]
    core.override_item(cider_jcu,     {
	    _cider         = ia_cider.chemistry.cider,
	    groups         = ia_util.merge_groups(cider_jcu_def.groups, { jcu_cider=1, }),
	    juice_type     = craft,
	    soured_alcohol = vinegar_jcu,
    })
    core.override_item(cider_jbo,     {
	    _cider         = ia_cider.chemistry.cider,
	    groups         = ia_util.merge_groups(cider_jbo_def.groups, { jbo_cider=1, }),
	    juice_type     = craft,
	    soured_alcohol = vinegar_jbo,
    })
    core.override_item(cider_jsb,     {
	    _cider         = ia_cider.chemistry.cider,
	    groups         = ia_util.merge_groups(cider_jsb_def.groups, { jsb_cider=1, }),
	    juice_type     = craft,
	    soured_alcohol = vinegar_jsb,
    })
    core.override_item(cider_jbu,     {
	    _cider         = ia_cider.chemistry.cider,
	    groups         = ia_util.merge_groups(cider_jbu_def.groups, { jbu_cider=1, }),
	    juice_type     = craft,
	    soured_alcohol = vinegar_jbu,
    })
    core.override_item(cider_jbw,     {
	    _cider         = ia_cider.chemistry.cider,
	    groups         = ia_util.merge_groups(cider_jbw_def.groups, { jbw_cider=1, }),
	    juice_type     = craft,
	    soured_alcohol = vinegar_jbw,
    })
    core.override_item(cider_source,  {
	    _cider         = ia_cider.chemistry.cider,
	    groups         = ia_util.merge_groups(cider_source_def.groups, { source_cider=1, }),
	    juice_type     = craft,
	    soured_alcohol = vinegar_source,
    })
    core.override_item(cider_flowing, {
	    _cider         = ia_cider.chemistry.cider,
	    groups         = ia_util.merge_groups(cider_flowing_def.groups, { flowing_cider=1, }),
	    juice_type     = craft,
	    soured_alcohol = vinegar_flowing,
    })

    local cider_jcu_def     = core.registered_nodes[cider_jcu]
    local cider_jbo_def     = core.registered_nodes[cider_jbo]
    local cider_jsb_def     = core.registered_nodes[cider_jsb]
    local cider_jbu_def     = core.registered_nodes[cider_jbu]
    local cider_jbw_def     = core.registered_nodes[cider_jbw]
    local cider_source_def  = core.registered_nodes[cider_source]
    local cider_flowing_def = core.registered_nodes[cider_flowing]
    assert(cider_jcu_def     .juice_type == craft)
    assert(drinks_jcu_def    .juice_type == cider_jcu_def    .juice_type)
    assert(drinks_jbo_def    .juice_type == cider_jbo_def    .juice_type)
    assert(drinks_jsb_def    .juice_type == cider_jsb_def    .juice_type)
    assert(drinks_jbu_def    .juice_type == cider_jbu_def    .juice_type)
    assert(drinks_jbw_def    .juice_type == cider_jbw_def    .juice_type)
    assert(drinks_source_def .juice_type == cider_source_def .juice_type)
    assert(drinks_flowing_def.juice_type == cider_flowing_def.juice_type)

    -- 
    -- 
    -- 

    assert(not core.registered_nodes[vinegar_jcu])
    assert(not core.registered_nodes[vinegar_jbo])
    assert(not core.registered_nodes[vinegar_jsb])
    assert(not core.registered_nodes[vinegar_jbu])
    assert(not core.registered_nodes[vinegar_jbw])
    assert(not core.registered_nodes[vinegar_source])
    assert(not core.registered_nodes[vinegar_flowing])

    local vinegar_groups = {                -- groups
		    --alcohol    = 1,
		    --cider      = 1,
		    vinegar    = 1,
		    drink      = 1,
		    flammable  = 2,
		    --food_sugar = 1,
		    juice      = 1,
		    --wort       = 1,
	    }
    placeable_buckets.register_liquid(
	    modname,         -- modname
	    color,           -- color
	    alpha - 50,      -- node_alpha
	    alpha,           -- alpha
	    id   ..'_vinegar', -- item_id
	    craft.." Vinegar", -- name
	    vinegar_groups,
	    'default:water_source', 'default:water_flowing',
	    vinegar_jbu, vinegar_jbw)
    placeable_buckets.register_drink_vessels(
	    modname,         -- modname
	    color,           -- color
	    vinegar_id,        -- item_id
	    craft.." Vinegar", -- name
	    vinegar_groups,
	    1, 0,            -- TODO
	    vinegar_source, vinegar_flowing,
	    vinegar_jbu,    vinegar_jbw)
    assert(core.registered_nodes[vinegar_jcu])
    assert(core.registered_nodes[vinegar_jbo])
    assert(core.registered_nodes[vinegar_jsb])
    assert(core.registered_nodes[vinegar_jbu])
    assert(core.registered_nodes[vinegar_jbw])
    assert(core.registered_nodes[vinegar_source])
    assert(core.registered_nodes[vinegar_flowing])
    assert(core.get_item_group(vinegar_jcu,     'vinegar') > 0)
    assert(core.get_item_group(vinegar_jbo,     'vinegar') > 0)
    assert(core.get_item_group(vinegar_jsb,     'vinegar') > 0)
    assert(core.get_item_group(vinegar_jbu,     'vinegar') > 0)
    assert(core.get_item_group(vinegar_jbw,     'vinegar') > 0)
    assert(core.get_item_group(vinegar_source,  'vinegar') > 0)
    assert(core.get_item_group(vinegar_flowing, 'vinegar') > 0)

    -- TODO vessel group types for distillery recipes
    local vinegar_jcu_def     = core.registered_nodes[vinegar_jcu]
    local vinegar_jbo_def     = core.registered_nodes[vinegar_jbo]
    local vinegar_jsb_def     = core.registered_nodes[vinegar_jsb]
    local vinegar_jbu_def     = core.registered_nodes[vinegar_jbu]
    local vinegar_jbw_def     = core.registered_nodes[vinegar_jbw]
    local vinegar_source_def  = core.registered_nodes[vinegar_source]
    local vinegar_flowing_def = core.registered_nodes[vinegar_flowing]
    core.override_item(vinegar_jcu,     {
	    _cider     = ia_cider.chemistry.vinegar,
	    groups     = ia_util.merge_groups(vinegar_jcu_def.groups, { jcu_vinegar=1, }),
	    juice_type = craft,
    })
    core.override_item(vinegar_jbo,     {
	    _cider     = ia_cider.chemistry.vinegar,
	    groups     = ia_util.merge_groups(vinegar_jbo_def.groups, { jbo_vinegar=1, }),
	    juice_type = craft,
    })
    core.override_item(vinegar_jsb,     {
	    _cider     = ia_cider.chemistry.vinegar,
	    groups     = ia_util.merge_groups(vinegar_jsb_def.groups, { jsb_vinegar=1, }),
	    juice_type = craft,
    })
    core.override_item(vinegar_jbu,     {
	    _cider     = ia_cider.chemistry.vinegar,
	    groups     = ia_util.merge_groups(vinegar_jbu_def.groups, { jbu_vinegar=1, }),
	    juice_type = craft,
    })
    core.override_item(vinegar_jbw,     {
	    _cider     = ia_cider.chemistry.vinegar,
	    groups     = ia_util.merge_groups(vinegar_jbw_def.groups, { jbw_vinegar=1, }),
	    juice_type = craft,
    })
    core.override_item(vinegar_source,  {
	    _cider     = ia_cider.chemistry.vinegar,
	    groups     = ia_util.merge_groups(vinegar_source_def.groups, { source_vinegar=1, }),
	    juice_type = craft,
    })
    core.override_item(vinegar_flowing, {
	    _cider     = ia_cider.chemistry.vinegar,
	    groups     = ia_util.merge_groups(vinegar_flowing_def.groups, { flowing_vinegar=1, }),
	    juice_type = craft,
    })

    local vinegar_jcu_def     = core.registered_nodes[vinegar_jcu]
    local vinegar_jbo_def     = core.registered_nodes[vinegar_jbo]
    local vinegar_jsb_def     = core.registered_nodes[vinegar_jsb]
    local vinegar_jbu_def     = core.registered_nodes[vinegar_jbu]
    local vinegar_jbw_def     = core.registered_nodes[vinegar_jbw]
    local vinegar_source_def  = core.registered_nodes[vinegar_source]
    local vinegar_flowing_def = core.registered_nodes[vinegar_flowing]
    assert(drinks_jcu_def     .juice_type == vinegar_jcu_def    .juice_type)
    assert(drinks_jbo_def     .juice_type == vinegar_jbo_def    .juice_type)
    assert(drinks_jsb_def     .juice_type == vinegar_jsb_def    .juice_type)
    assert(drinks_jbu_def     .juice_type == vinegar_jbu_def    .juice_type)
    assert(drinks_jbw_def     .juice_type == vinegar_jbw_def    .juice_type)
    assert(drinks_source_def  .juice_type == vinegar_source_def .juice_type)
    assert(drinks_flowing_def .juice_type == vinegar_flowing_def.juice_type)
end

--
--
--

function ia_cider.is_alcohol(nodename)
    if (core.get_item_group(nodename, 'alcohol')   == 0) then return false end
    if (core.get_item_group(nodename, 'brandy')    >  0) then return false end
    if (core.get_item_group(nodename, 'cider')     >  0) then return false end
    assert(core.get_item_group(nodename, 'juice')   == 0)
    assert(core.get_item_group(nodename, 'syrup')   == 0)
    assert(core.get_item_group(nodename, 'vinegar') == 0)
    assert(core.get_item_group(nodename, 'wort')    == 0)
    assert(not ia_cider.is_brandy (nodename))
    assert(not ia_cider.is_cider  (nodename))
    assert(not ia_cider.is_juice  (nodename))
    assert(not ia_cider.is_syrup  (nodename))
    assert(not ia_cider.is_vinegar(nodename))
    assert(not ia_cider.is_wort   (nodename))
    return true
end
function ia_cider.is_brandy(nodename)
    if (core.get_item_group(nodename, 'brandy')   == 0) then return false end
    assert(core.get_item_group(nodename, 'alcohol') >  0)
    assert(core.get_item_group(nodename, 'cider')   == 0)
    assert(core.get_item_group(nodename, 'juice')   == 0)
    assert(core.get_item_group(nodename, 'syrup')   == 0)
    assert(core.get_item_group(nodename, 'vinegar') == 0)
    assert(core.get_item_group(nodename, 'wort')    == 0)
    assert(not ia_cider.is_alcohol(nodename))
    assert(not ia_cider.is_cider  (nodename))
    assert(not ia_cider.is_juice  (nodename))
    assert(not ia_cider.is_syrup  (nodename))
    assert(not ia_cider.is_vinegar(nodename))
    assert(not ia_cider.is_wort   (nodename))
    return true
end
function ia_cider.is_cider(nodename)
    if (core.get_item_group(nodename, 'cider')   == 0) then return false end
    assert(core.get_item_group(nodename, 'alcohol') >  0)
    assert(core.get_item_group(nodename, 'juice')   >  0)
    if (core.get_item_group(nodename, 'brandy')  >  0) then return false end
    if (core.get_item_group(nodename, 'syrup')   >  0) then return false end
    if (core.get_item_group(nodename, 'vinegar') >  0) then return false end
    if (core.get_item_group(nodename, 'wort')    >  0) then return false end
    assert(not ia_cider.is_alcohol(nodename))
    assert(not ia_cider.is_brandy (nodename))
    assert(not ia_cider.is_juice  (nodename))
    assert(not ia_cider.is_syrup  (nodename))
    assert(not ia_cider.is_vinegar(nodename))
    assert(not ia_cider.is_wort   (nodename))
    return true
end
function ia_cider.is_juice(nodename)
    if (core.get_item_group(nodename, 'juice')   == 0) then return false end
    if (core.get_item_group(nodename, 'alcohol') >  0) then return false end
    if (core.get_item_group(nodename, 'brandy')  >  0) then return false end
    if (core.get_item_group(nodename, 'cider')   >  0) then return false end
    if (core.get_item_group(nodename, 'syrup')   >  0) then return false end
    if (core.get_item_group(nodename, 'vinegar') >  0) then return false end
    if (core.get_item_group(nodename, 'wort')    >  0) then return false end
    assert(not ia_cider.is_alcohol(nodename))
    assert(not ia_cider.is_brandy (nodename))
    assert(not ia_cider.is_cider  (nodename))
    assert(not ia_cider.is_syrup  (nodename))
    assert(not ia_cider.is_vinegar(nodename))
    assert(not ia_cider.is_wort   (nodename))
    return true
end
function ia_cider.is_syrup(nodename)
    if (core.get_item_group(nodename, 'syrup')   == 0) then return false end
    assert(core.get_item_group(nodename, 'juice') > 0)
    if (core.get_item_group(nodename, 'alcohol') >  0) then return false end
    if (core.get_item_group(nodename, 'brandy')  >  0) then return false end
    if (core.get_item_group(nodename, 'cider')   >  0) then return false end
    if (core.get_item_group(nodename, 'vinegar') >  0) then return false end
    if (core.get_item_group(nodename, 'wort')    >  0) then return false end
    assert(not ia_cider.is_alcohol(nodename))
    assert(not ia_cider.is_brandy (nodename))
    assert(not ia_cider.is_cider  (nodename))
    assert(not ia_cider.is_juice  (nodename))
    assert(not ia_cider.is_vinegar(nodename))
    assert(not ia_cider.is_wort   (nodename))
    return true
end
function ia_cider.is_wort(nodename)
    if not ia_sugar.is_wort(nodename)                  then return false end
    assert(core.get_item_group(nodename, 'juice') > 0)
    assert(core.get_item_group(nodename, 'wort') == 0)
    if (core.get_item_group(nodename, 'alcohol') >  0) then return false end
    if (core.get_item_group(nodename, 'brandy')  >  0) then return false end
    if (core.get_item_group(nodename, 'cider')   >  0) then return false end
    --if (core.get_item_group(nodename, 'syrup')   >  0) then return false end
    if (core.get_item_group(nodename, 'vinegar') >  0) then return false end
    assert(not ia_cider.is_alcohol(nodename))
    assert(not ia_cider.is_brandy (nodename))
    assert(not ia_cider.is_cider  (nodename))
    assert(not ia_cider.is_juice  (nodename))
    assert(not ia_cider.is_syrup  (nodename))
    assert(not ia_cider.is_vinegar(nodename))
    return true
end
function ia_cider.is_vinegar(nodename)
    if (core.get_item_group(nodename, 'vinegar')   == 0) then return false end
    assert(core.get_item_group(nodename, 'alcohol') == 0)
    assert(core.get_item_group(nodename, 'brandy')  == 0)
    assert(core.get_item_group(nodename, 'cider')   == 0)
    assert(core.get_item_group(nodename, 'juice')   == 0)
    assert(core.get_item_group(nodename, 'syrup')   == 0)
    assert(core.get_item_group(nodename, 'wort')    == 0)
    assert(not ia_cider.is_alcohol(nodename))
    assert(not ia_cider.is_brandy (nodename))
    assert(not ia_cider.is_cider  (nodename))
    assert(not ia_cider.is_juice  (nodename))
    assert(not ia_cider.is_syrup  (nodename))
    assert(not ia_cider.is_wort   (nodename))
    return true
end
function ia_cider.is_yogurt(nodename)
    return (core.get_item_group(nodename, 'yogurt') > 0)
end
function ia_cider.is_milk(nodename)
    if (core.get_item_group(nodename, 'milk') == 0) then return false end
    if ia_cider.is_yogurt(nodename)                 then return false end
    return true
end
--
--
--

-- TODO need to be able to increase gravity by using an item on it
-- TODO need to be able to increase alcohol (fortify) by using brandy on it

function ia_cider.is_aerobic_at(pos)
	local node       = core.get_node(pos)
	--local is_vessel  = (core.get_item_group(node.name, 'vessel') > 0)
	--local is_bucket  = (core.get_item_group(node.name, 'bucket') > 0)
	-- TODO liquids
	--assert(is_vessel or is_bucket, node.name)
	local above      = vector.add(pos, {x=0, y=1, z=0})
	local above_n    = core.get_node(above)
	--local above_def  = core.registered_nodes[above_n.name]
	return (above_n.name == 'air')
end

core.register_abm({
    label     = "Fermentation",
    nodenames = {
	    'group:alcohol',
	    --'group:brandy',
	    'group:cider',
	    'group:juice',
	    'group:milk',
	    'group:syrup',
	    'group:vinegar',
	    --'group:wort',
	    --'group:yogurt',
    },
    --interval  = 15,
    interval  = 1, -- FIXME only during debug
    chance    = 1,
    action    = function(pos, node)
	    local def     = core.registered_nodes[node.name]
	    local data    = def._cider
	    assert(type(data)         == 'table')
	    assert(type(data.aw)      == 'number')
	    assert(type(data.alcohol) == 'number')
	    assert(type(data.gravity) == 'number')
	    assert(type(data.ph)      == 'number')
	    assert(type(data.vinegar) == 'number')
	    assert(data.aw ~= 0 or data.alcohol ~= 0 or data.gravity ~= 0 or data.ph ~= 0 or data.vinegar ~= 0, 'node: '..node.name..', data: '..tostring(data))
	    local meta    = core.get_meta(pos)
--if meta:contains(ia_sugar.attr.temperature) then core.log('sugar temp: '..tostring(ia_sugar.attr.temperature)) end
--core.log('env heat: '..tostring(climate_api.environment.get_heat(pos)))
	    --local temp    = (meta:contains(ia_sugar.attr.temperature) and meta:get_float(ia_sugar.attr.temperature) or climate_api.environment.get_heat(pos)) -- TODO ia_space
	    local temp    = (meta:contains(ia_sugar.attr.temperature) and meta:get_float(ia_sugar.attr.temperature) or ia_space.get_ambient_celsius(pos)) -- TODO more nuance
	    local aw      = (meta:contains(ia_cider.attr.aw)          and meta:get_float(ia_cider.attr.aw)          or data.aw)
	    local alcohol = (meta:contains(ia_cider.attr.alcohol)     and meta:get_float(ia_cider.attr.alcohol)     or data.alcohol)
	    local gravity = (meta:contains(ia_cider.attr.gravity)     and meta:get_float(ia_cider.attr.gravity)     or data.gravity)
	    local ph      = (meta:contains(ia_cider.attr.ph)          and meta:get_float(ia_cider.attr.ph)          or data.ph)
	    local vinegar = (meta:contains(ia_cider.attr.vinegar)     and meta:get_float(ia_cider.attr.vinegar)     or data.vinegar)
	    local is_a    = ia_cider.is_aerobic_at(pos)
	    assert(aw ~= 0 or alcohol ~= 0 or gravity ~= 0 or ph ~= 0 or vinegar ~= 0, 'node: '..node.name)
	    assert(temp       ~= nil)
	    assert(gravity    ~= nil)
	    assert(alcohol    ~= nil)
	    assert(vinegar    ~= nil)
	    assert(ph         ~= nil)
	    assert(aw         ~= nil)
            assert(is_a       ~= nil, 'is_a: '..tostring(is_a))

	    local min_temp    =  5    -- Too cold, yeast goes dormant
	    local max_temp    = 45    -- Too hot, yeast diesA
	    local ideal_temp  = 32    -- Peak fermentation speed
	    local min_aw      =  0.90 -- Minimum water activity for most fermentation
	    local min_alcohol =  0.2  -- Point where liquid is considered "alcohol"
	    local max_alcohol =  0.15 -- Natural yeast death at ~15% ABV
	    local max_gravity =  1.20 -- High sugar (Wort) inhibits yeast (osmotic stress)
	    local min_ph      =  2.4  -- Maximum acidity (cannot go lower)
	    local max_ph      =  7.0  -- Neutral/Milk range
	    local max_vinegar =  0.05 -- Point where liquid is considered "vinegar"

            -- [Logic: Fermentation Speed]
            -- Fermentation accelerates with heat (up to a point) and high water activity.
            local progress_factor   = 0
            if  (temp    > min_temp)
	    and (temp    < max_temp)
	    and (aw      > min_aw)
	    and (alcohol < max_alcohol)
	    and (gravity < max_gravity)
	    and (ph      > min_ph)
	    and (ph      < max_ph)
	    then
		    -- Calculate temperature efficiency (0.0 to 1.0)
		    local t_dist    = math.abs(temp - ideal_temp)
		    local t_range   = (temp > ideal_temp) and (max_temp - ideal_temp) or (ideal_temp - min_temp)
		    local t_factor  = math.max(0, 1 - (t_dist / t_range))
		    -- aw factor: activity scales up as it approaches 1.0
		    local aw_factor = (aw - min_aw) / (1.0 - min_aw)
		    -- Base rate: adjusted by ABM interval (15s)
		    progress_factor = t_factor * aw_factor * 0.01
            end

            -- [Logic: Chemistry Shifts]
	    local new_aw      = aw
            local new_alcohol = alcohol
            local new_gravity = gravity
            local new_ph      = ph
            local new_vinegar = vinegar
	    assert(new_aw ~= 0 or new_alcohol ~= 0 or new_gravity ~= 0 or new_ph ~= 0 or new_vinegar ~= 0, 'node: '..node.name)

	    -- 1. Primary Fermentation (Sugar -> Alcohol)
            -- Only happens if there is sugar (gravity > 1.0) and alcohol isn't too high.
	    if gravity > 1.0 and alcohol < max_alcohol then
		    -- Standard conversion: sugar drops, alcohol rises
		    local conversion = progress_factor * 0.1
		    new_gravity      = math.max(1.0, gravity - conversion)
		    new_alcohol      = math.min(max_alcohol, alcohol + (conversion * 0.48)) -- ~0.48 yield
		    -- Acidity usually increases slightly during fermentation
		    new_ph           = math.max(min_ph, ph - (conversion * 0.5))
            end
	    assert(new_aw ~= 0 or new_alcohol ~= 0 or new_gravity ~= 0 or new_ph ~= 0 or new_vinegar ~= 0, 'node: '..node.name)

            -- 2. Acetification (Alcohol -> Vinegar)
            -- Requires oxygen (aerobic) and alcohol to convert.
            --if is_a and alcohol > 0 then
            if is_a and alcohol > 0.005 then
		    -- Acetobacter is aerobic; converts ethanol to acetic acid
		    local acetification = progress_factor * 0.05
		    new_alcohol = math.max(0, alcohol - acetification)
		    new_vinegar = vinegar + (acetification * 0.8)
		    new_ph      = math.max(min_ph, ph - (acetification * 1.5))
            end
	    assert(new_aw ~= 0 or new_alcohol ~= 0 or new_gravity ~= 0 or new_ph ~= 0 or new_vinegar ~= 0, 'node: '..node.name)

	    local repl_id     = nil
	    if ia_cider.is_alcohol(node.name) and new_vinegar >= max_vinegar then
		repl_id       = def.soured_alcohol
		assert(repl_id ~= nil)
	    end
	    if ia_cider.is_brandy (node.name) and new_vinegar >= max_vinegar then
		repl_id       = def.soured_alcohol
		assert(repl_id ~= nil)
	    end
	    if ia_cider.is_cider  (node.name) and new_vinegar >= max_vinegar then
		repl_id       = def.soured_alcohol
		assert(repl_id ~= nil)
	    end
	    if ia_cider.is_juice  (node.name) and new_alcohol >= min_alcohol then
		repl_id       = def.fermented_juice
		assert(repl_id ~= nil)
	    end
	    if ia_cider.is_syrup  (node.name) and new_alcohol >= min_alcohol then
		repl_id       = def.fermented_juice
		assert(repl_id ~= nil)
	    end
	    --if ia_cider.is_wort   (node.name) and new_alcohol >= min_alchol then
	    --    -- too high gravity ; too low aw ?
	    --end
	    --if ia_cider.is_vinegar(node.name) and ... then
	    --    -- too low ph ?
	    --end
	    if ia_cider.is_milk   (node.name) and (new_ph < 4.6 or new_vinegar > 0.02) then
		repl_id       = def.fermented_juice
		assert(repl_id ~= nil)
	    end

	    if repl_id ~= nil then
                assert(core.registered_nodes[repl_id])
	        --core.set_node(pos, {name = repl_id, param2 = node.param2})
	        core.swap_node(pos, {name = repl_id, param2 = node.param2})
		--node          = core.get_node(pos)
		def           = core.registered_nodes[repl_id]
		assert(def)
	        meta          = core.get_meta(pos)
	    end

	    -- TODO slightly increase temperature ?
	    meta:set_float(ia_cider.attr.aw,      new_aw)
	    meta:set_float(ia_cider.attr.alcohol, new_alcohol)
	    meta:set_float(ia_cider.attr.ph,      new_ph)
	    meta:set_float(ia_cider.attr.gravity, new_gravity)
	    meta:set_float(ia_cider.attr.vinegar, new_vinegar)

	    local desc = def.description
            meta:set_string("infotext",
	        desc         ..
	        '\nTemperature: '..tostring(temp)       ..
		'\nAW         : '..tostring(new_aw)     ..
		'\nAlcohol    : '..tostring(new_alcohol)..
		'\npH         : '..tostring(new_ph)     ..
		'\nGravity    : '..tostring(new_gravity)..
		'\nVinegar    : '..tostring(new_vinegar))
    end,
})

-- storage/aging barrel/silo appliance ?

-- TODO lies and re-racking
-- TODO lacto fermentation
