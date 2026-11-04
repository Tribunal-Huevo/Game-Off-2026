class_name CardData extends Resource

var id: int 
var palo: Card.Palos
var value: int


static func new_data(i: int, p: Card.Palos, v: int) -> CardData:
	var data = CardData.new()
	data.id = i
	data.palo = p
	data.value = v
	
	return data
