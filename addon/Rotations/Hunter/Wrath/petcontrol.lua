local petcontrol = function()
			local _, enabled = GetSetting("petcontrol")
			local _, enabledi = GetSetting("intimidation")
			local valuepet, enabledmend = GetSetting("mendpet")
			local enemies = ni.unit.enemiesinrange("player", 30)
			local units = ni.unit.unitstargeting("pet")
			if not data.youInRaid() and not data.youInInstance() then
				if
					data.casterStop("target") or data.casterStop("pettarget") or data.meleeStop("pettarget") or
						not ni.unit.exists("playerpet") or
						UnitIsDeadOrGhost("playerpet")
				 then
					return false
				end
				if UnitAffectingCombat("pet") then
					for i = 1, #units do
						local target = units[i].guid
						local pettarget = UnitGUID("pettarget")
						if not IsPetAttackActive() then
							if data.casterStop(target) then
								return false
							else
								if enabled then
									ni.player.runtext("/petattack " .. target)
								end
							end
						end
					end
				end
				if #enemies >= 1 and UnitExists("pet") and not UnitIsDeadOrGhost("pet") then
					if attackingtime == nil then
						attackingtime = 0
					end
					local playerguid = UnitGUID("player")
					local petTarget = UnitGUID("pettarget")
					local playerTarget = UnitGUID("target")
					if enabled and UnitExists("pettarget") then
						for i = 1, #enemies do
							local target = enemies[i].guid
							local objtarget = ni.objects[target]
							if ni.unit.debuff(target, skills.ScareBeast.id, "player") then
								return false
							else
								if
									enabled and enabledi and GetTime() - attackingtime > 5 and ni.spell.shouldinterrupt(target) and
										target ~= petTarget and
										UnitAffectingCombat(target) and
										IsSpellKnown(19577)
								 then
									ni.player.runtext("/petattack " .. target)
									attackingtime = GetTime()
									if PetInRange("target") then
										ni.spell.cast(19577, target)
									end
								elseif
									GetTime() - attackingtime > 5 and UnitAffectingCombat("player") and objtarget:target() == playerguid and
										target ~= petTarget and
										UnitAffectingCombat(target)
								 then
									if enabled then
										ni.player.runtext("/petattack " .. target)
										attackingtime = GetTime()
									end
								else
									if
										GetTime() - attackingtime > 5 and UnitAffectingCombat("player") and UnitAffectingCombat("pet") and
											not UnitIsUnit("target", "pettarget")
									 then
										if enabled then
											ni.player.runtext("/petattack target")
											attackingtime = GetTime()
											return true
										end
									end
								end
							end
						end
					else
						if
							petTarget ~= playerTarget and playerTarget ~= nil and not ni.unit.debuff("target", GetSpellInfo(14309), "player") and
								not ni.unit.debuff("target", GetSpellInfo(60210), "player") and
								not ni.unit.debuff("target", skills.ScareBeast.id)
						 then
							if enabled then
								ni.player.runtext("/petattack")
							end
						end
					end
					if
						enabledmend and ni.unit.hp("pet") < valuepet and not ni.unit.buff("pet", skills.MendPet.id) and
							ni.unit.distance("player", "pet") < 10 and
							ni.spell.available(skills.MendPet.id)
					 then
						ni.spell.cast(skills.MendPet.name)
						return true
					end
				end
				if not ni.unit.exists("target") and IsPetAttackActive() then
					ni.player.runtext("/petfollow")
				end
			else
				return false
			end
		end
