// Формат строки: слово|перевод|пример. Слово служит ключом прогресса,
// поэтому оно должно быть уникальным во всех уровнях.
let wordsA1 = """
apple|яблоко|I eat an apple every day.
water|вода|Can I have some water?
bread|хлеб|We need to buy bread.
house|дом|They live in a big house.
family|семья|My family is very small.
friend|друг|She is my best friend.
mother|мама, мать|My mother is a doctor.
father|папа, отец|His father works at night.
brother|брат|I have one brother.
sister|сестра|Her sister is ten years old.
child|ребёнок|The child is sleeping.
school|школа|The school is near my house.
teacher|учитель|Our teacher is very kind.
book|книга|This book is interesting.
table|стол|The keys are on the table.
window|окно|Open the window, please.
door|дверь|Close the door behind you.
city|город|London is a big city.
street|улица|Our street is quiet.
car|машина|His car is red.
dog|собака|The dog wants to play.
cat|кошка|The cat is under the bed.
day|день|Have a nice day!
night|ночь|It is cold at night.
morning|утро|I drink coffee in the morning.
evening|вечер|We watch films in the evening.
week|неделя|There are seven days in a week.
month|месяц|My birthday is next month.
year|год|I started this year.
time|время|What time is it?
today|сегодня|Today is Monday.
tomorrow|завтра|See you tomorrow!
yesterday|вчера|Yesterday it rained.
now|сейчас|I am busy now.
always|всегда|She always smiles.
never|никогда|I never eat meat.
often|часто|We often walk in the park.
big|большой|That is a big tree.
small|маленький|My room is small.
good|хороший|It is a good idea.
bad|плохой|The weather is bad today.
new|новый|I have a new phone.
old|старый|This is an old building.
hot|горячий, жаркий|The tea is too hot.
cold|холодный|My hands are cold.
happy|счастливый|I am happy to see you.
sad|грустный|Why are you sad?
beautiful|красивый|What a beautiful garden!
easy|лёгкий, простой|The test was easy.
difficult|трудный|This question is difficult.
to go|идти, ехать|I go to work by bus.
to come|приходить|Come to my house tonight.
to eat|есть, кушать|We eat dinner at seven.
to drink|пить|He drinks a lot of water.
to sleep|спать|I sleep eight hours.
to work|работать|She works in a bank.
to live|жить|Where do you live?
to read|читать|I like to read in bed.
to write|писать|Write your name here.
to speak|говорить|Do you speak English?
to listen|слушать|Listen to me, please.
to see|видеть|I can see the sea.
to know|знать|I don't know the answer.
to want|хотеть|I want to go home.
to like|нравиться|I like this song.
to love|любить|They love their children.
to buy|покупать|I want to buy a bike.
to give|давать|Give me your hand.
to take|брать|Take an umbrella with you.
to help|помогать|Can you help me?
to open|открывать|The shop opens at nine.
to play|играть|The boys play football.
to walk|ходить пешком|I walk to school.
to run|бегать|He runs every morning.
to think|думать|I think you are right.
food|еда|The food here is great.
milk|молоко|I drink tea with milk.
egg|яйцо|I had two eggs for breakfast.
fish|рыба|We are having fish tonight.
meat|мясо|He doesn't eat meat.
breakfast|завтрак|Breakfast is ready.
dinner|ужин|What's for dinner?
money|деньги|I have no money with me.
shop|магазин|The shop is closed.
work|работа|I am late for work.
room|комната|The room is clean.
bed|кровать|Go to bed!
hand|рука, кисть|Wash your hands.
head|голова|My head hurts.
eye|глаз|She has green eyes.
name|имя|What is your name?
sun|солнце|The sun is shining.
rain|дождь|I don't like rain.
snow|снег|The snow is white.
tree|дерево|There is a bird in the tree.
flower|цветок|He gave her a flower.
bird|птица|The bird is singing.
train|поезд|The train leaves at six.
country|страна|Which country are you from?
question|вопрос|May I ask a question?
"""

let wordsA2 = """
airport|аэропорт|We arrived at the airport early.
ticket|билет|I bought a ticket online.
luggage|багаж|Where can I leave my luggage?
journey|поездка, путешествие|The journey took five hours.
passport|паспорт|Don't forget your passport.
bridge|мост|The bridge is closed for repairs.
building|здание|It is the tallest building here.
neighbour|сосед|Our neighbour has three cats.
kitchen|кухня|She is cooking in the kitchen.
bathroom|ванная комната|The bathroom is upstairs.
furniture|мебель|We need new furniture.
mirror|зеркало|He looked in the mirror.
towel|полотенце|Bring a towel to the beach.
blanket|одеяло|I need a warm blanket.
fridge|холодильник|The milk is in the fridge.
weather|погода|The weather changed quickly.
cloud|облако|There isn't a cloud in the sky.
wind|ветер|The wind is very strong.
river|река|They swam in the river.
mountain|гора|We climbed the mountain.
forest|лес|It is dark in the forest.
island|остров|They live on a small island.
health|здоровье|Sleep is good for your health.
medicine|лекарство|Take this medicine twice a day.
hospital|больница|He is still in hospital.
pain|боль|I feel pain in my back.
tooth|зуб|I have to have a tooth out.
stomach|живот, желудок|My stomach hurts.
tired|уставший|I'm too tired to cook.
hungry|голодный|Are you hungry?
thirsty|испытывающий жажду|The run made me thirsty.
angry|злой, сердитый|Please don't be angry with me.
afraid|испуганный, боящийся|She is afraid of spiders.
bored|скучающий|The kids are bored at home.
excited|взволнованный, в предвкушении|I'm excited about the trip.
surprised|удивлённый|We were surprised by the news.
polite|вежливый|He is always polite to guests.
lazy|ленивый|I feel lazy on Sundays.
clever|умный|What a clever dog!
quiet|тихий|The library is a quiet place.
loud|громкий|The music is too loud.
empty|пустой|The bottle is empty.
full|полный|The bus was full.
heavy|тяжёлый|This bag is heavy.
cheap|дешёвый|We found a cheap hotel.
expensive|дорогой|That watch is expensive.
dangerous|опасный|It is dangerous to swim here.
safe|безопасный|Is this area safe?
important|важный|Health is more important than money.
different|другой, разный|We have different opinions.
to arrive|прибывать|The train arrives at noon.
to leave|уходить, покидать|We have to leave now.
to stay|оставаться|Stay at home if you are ill.
to travel|путешествовать|She travels a lot for work.
to visit|посещать|We visited an old castle.
to choose|выбирать|Choose any colour you like.
to decide|решать|I can't decide what to wear.
to forget|забывать|Don't forget to call me.
to remember|помнить|I remember that day well.
to understand|понимать|I don't understand this word.
to explain|объяснять|Can you explain the rule?
to learn|учить, узнавать|I'm learning to drive.
to teach|преподавать, учить|She teaches history.
to answer|отвечать|Nobody answered the phone.
to believe|верить|I don't believe you.
to hope|надеяться|I hope you feel better.
to try|пытаться, пробовать|Try this soup, it's delicious.
to begin|начинать|The lesson begins at ten.
to finish|заканчивать|Have you finished your work?
to wait|ждать|Wait for me outside.
to send|отправлять|I'll send you a photo.
to receive|получать|Did you receive my letter?
to borrow|брать взаймы|Can I borrow your pen?
to lend|давать взаймы|He lent me some money.
to spend|тратить, проводить|I spend too much on coffee.
to pay|платить|Can I pay by card?
to sell|продавать|They sold their house.
to break|ломать, разбивать|Who broke the window?
to build|строить|They are building a new road.
to carry|нести|Let me carry your bag.
to throw|бросать|Throw me the ball.
to catch|ловить|Catch the ball!
to laugh|смеяться|Everyone laughed at the joke.
to cry|плакать|The baby started to cry.
to meet|встречать, знакомиться|Let's meet at the station.
to invite|приглашать|They invited us to the wedding.
to win|выигрывать|Our team won the game.
to lose|терять, проигрывать|I always lose my keys.
to wear|носить (одежду)|She is wearing a blue dress.
to cook|готовить еду|My dad cooks very well.
holiday|отпуск, праздник|We are on holiday in Spain.
present|подарок|Thank you for the present!
job|работа, должность|He is looking for a job.
language|язык (речь)|How many languages do you speak?
age|возраст|We are the same age.
advice|совет|Can you give me some advice?
mistake|ошибка|Everybody makes mistakes.
idea|идея|That's a great idea.
almost|почти|Dinner is almost ready.
together|вместе|Let's do it together.
"""
