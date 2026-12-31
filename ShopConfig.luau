-- Create a Developer Product for each entry on the Creator Hub, then paste its id over the 0.
-- "price" is only the label shown in the shop; give the product the same price.
local function p(key,group,amount,price) return {key=key,group=group,amount=amount,price=price,id=0} end
return {
 p("dice1","dice",1,69),p("dice2","dice",2,299),p("dice3","dice",3,499),
 p("snipe1","lucky",1,14),p("snipe3","lucky",3,39),p("snipe10","lucky",10,119),p("snipe25","lucky",25,269),
 p("cash1","cash",50000,24),p("cash2","cash",151000,59),p("cash3","cash",500000,79),p("cash4","cash",1000000,199),
 p("range1","range",360,39),p("range2","range",1200,99),p("range3","range",2400,179),
 -- Gamepasses: create a Game Pass for each and paste its id over the 0.
 p("money2","pass",2,149),p("range2x","pass",2,149),p("gold5","pass",5,399),p("luck10","pass",10,499),
}
