# Life sim

## 1. Cell Detection

- 모든 생활형 컨텐츠의 기본이 됨
- 모든 타일은 tilemap.tres에 저장되고, 플레이어의 커서는 terrain과 타일맵 레이어에 따라서 지정된 액션을 수행할 수 있음.

판정 순서: Object > Building 노드(문) > 타일

타일 우선순위 (뒤로 갈수록 우선): Back < Tilled < Watered < Path < Building < Water

- 모든 타일은 back + 옵셔널한 다른 타일로 나눠짐. 오브젝트는 타일이 아닌 WorldObject.
- 여러 레이어가 겹친 칸은 우선순위가 가장 높은 타일 하나가 액션을 결정함. (예: 물 위에 벽이 있으면 building)
- front는 판정에서 제외. 막아야 하는 칸은 building으로 막음.
- 갈린 흙과 물 준 흙은 스냅샷이 원본이고, 레이어는 그 결과를 그린 것.
- 만약 back이 없는 타일이 있다면, 현 버전 기준으로 에러. 맵 로드 시 한 번 검사함.

- 타일별 액션

- back이고, interactable 스냅샷에 존재할 경우만 해당함.
- [back]: tillGround terrain 체크, place object
- [back, tilled]: 물 주기, 씨앗 심기, place object, 되돌리기
- [back, tilled, watered]: 씨앗 심기, place object, 되돌리기(watered -> back)
- [back, path]: 상호작용 없음 (경작, 설치 모두 불가)
- [back, water]: 물 마시기, 병에 물 담기, 물뿌리개 채우기, 낚시(현 버전에는 없음)
- [back, building]: 상호작용 없음

## 2. Map Snapshot

- 현재 세가지 레이어가 존재함

```
var interactable_snapshots: Dictionary = {}
var spawner_shopshots: Dictionary = {}
var object_snapshots: Dictionary = {}
```

1. interactable - 각 맵에 static하게 존재하는 밟을 수 있고, 상호작용 가능한 타일

### Note: 해당 static 레이어는 json으로 이전 중에 생기는 것으로, 나중에는 json형식으로 전체 맵이 변경되어야 함.

2. spanwer - 게임 시작 시 랜덤하게 지정되는 자원 스포너 타일. 해당 타일이 비어있는 경우.[back]만 존재하고, 해당 위치에 오브젝트가 없는 경우 time_manager에서 실행함.

3. object - 1에서 지정되고 제거되는 상호작용 가능한 WorldObject

- 오브젝트 종류
- water_source: 이슬 수집기 및 물을 저장하고 얻을 수 있는 오브젝트
- foragables: 상호작용으로 획득하는 야생 작물들
- salvagables: 도구로 부술 수 있는 잔해.
- natures: 나무, 풀, 돌 등 도구로 부술 수 있는 자연물
- crafting_station: 상호작용을 통해 crafting ui를 여는 오브젝트
- fueled_station: 상호작용으로 연료를 넣고 crafting ui를 여는 오브젝트. 연료를 넣었을 시 light 생성

이외의 것들은 모두 deco로써 building 타일맵에 존재하고 스냅샷에 존재하지 않음.

## 3. Spread

- 밤을 보내는 액션 중 실행되는 자원 재생성 로직
- time_manager에서 실행
- type=nature일 경우에만 확장함
- tree - red pine tree만.
  - (스타듀 참고) 다 자란 나무마다 하루 15%로 ±3칸(7x7) 중 한 곳에 씨앗을 심음. 그 칸이 막혀 있으면 그날은 실패. 농장에서만 번식함.
  - (스타듀 참고) 성장은 하루 20%로 1단계. 주변 8칸에 다 자란 나무가 있으면 다 자라기 직전 단계에서 멈춤. 겨울에는 대부분 성장하지 않음.
- grass -
  - (스타듀 참고) 포기마다 하루 65%로 처리. 밀도가 4 미만이면 0~2 증가, 4면 상하좌우 칸마다 25%로 밀도 1~2짜리 새 풀 생성.
  - (스타듀 참고) 경작 가능하고 비어 있는 칸에만 번짐. 겨울에는 멈춤.
- stone -
  - (스타듀 참고) 돌마다 확률을 굴리지 않고, 맵 전체에서 하루 N번 시도함. 보통 5~10회, 가끔 10~20회. 비 오면 2배, 매월 1일 5배, 농장 밖은 절반.
  - (스타듀 참고) 시도마다 맵의 오브젝트 하나를 뽑아 주변 8칸 중 하나를 고름. 뽑힌 것이 돌이나 나뭇가지면 50%로 돌 또는 나뭇가지 생성, 잡초면 잡초 생성, 그 외에는 생성 없음.
  - (스타듀 참고) 경작지, 깔아 둔 길, 일부 설치물은 덮어써서 파괴함. 울타리와 상자는 제외. 겨울에는 멈춤.
  - (스타듀 참고) 큰 바위는 번지지 않음.

## 4. Radiation Zone

### 4-1. spreading

- 중심부(현재는 radiation barrel)을 기반으로 퍼져나가는 로직
- 영향을 받는 타일은 시각적으로 차이가 나야 함. -> 새 지형? szadi wetland or marsh
- 새 지형에서만 자라는 자연물이 필요함

- 플레이어는 해당 부분의 확산을 막아야 함. -> 해바라기?

## 5. Map Layout and Tile Conversion

1. 사막

- 농장이 위치한 곳
- 주로 곤충들이 서식함(개미 + 찾아볼 것 https://megamicrobats.itch.io/beetlepack)
- 물을 얻을 수 있는 곳은 동굴 내부의 샘 - 방사능이 있어서 끓여야 함
- 연결되는 맵: 동굴, 숲, 도시 폐허, 방사능 숲. 각 연결되는 부분은 특정한 기믹이 있어서 죽을 수 있고, 해체해서 안전을 확보해야 함.
- 어떤 인게임 플래그를 통해서 방사능 부분이 번지기 시작함

2. 방사능 숲

- 늪지대 느낌 https://szadiart.itch.io/rpg-worlds-marshland https://szadiart.itch.io/rpg-worlds-wetland https://szadiart.itch.io/rpg-worlds-strange-land

- 각종 돌연변이 생물 및 식생이 존재함
- 자연 자원을 얻기 위해서 자주 들러야 함.

3. 도시 폐허

- 각종 잔해를 수집하기 위해서 들러야 함
- 좀비 관련 적들이 등장함

- 농장은 최대한 barren 느낌을 주는 것이 좋겠음 -> 방사능 영역이 계속 퍼지는데, 방사능을 퍼뜨리게 하는 방사능 오염된 식생이 자랄 게 없는 황무지에는 퍼지기 어렵다는 설정

## 4. prefab

- godot에서 2d prefab으로 어디까지 할 수 있는지?
- 버려진 농장인데, 프리팹 타일에 따라서 밭을 추가하고 거기에 특정한 WOrldobject가 생성되고 그게 코드에 다 반영되는지 확인 필요함
- 안되면 코드로 읽어서 레벨 씬 자체에서 가져와서 그리게 할것

# Exploration & Combat

## pproximity tick

- 플레이어 근처에 일정 주기로 tick을 돌려서 오브젝트를 확인,
- 적 - 소리, 캠프파이어 - 소리, 방사능 - 피해 등의 효과

## 1. Lighting System

- 24:00 이후로 시간이 흐르지 않기 때문에 이에 맞게 패널티를 주기 위해서 생각해야
- 다양한 디버프 필요

- 플레이어는 디버프를 제거하기 위해 다양한 광원을 사용함

1. 월드 오브젝트 - 불이 켜진 모닥불 같은 경우
2. 횃불 - 들고 다닐 수 있도록
