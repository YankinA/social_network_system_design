
# System Design социальной сети для курса по System Design

## Функциональные требования

- Посты с фотографиями, описанием и привязкой к геопозиции
- Оценка постов
- Комментарии к постам
- Подписка на путешественников
- Поиск популярных мест
- Просмотр постов из популярных мест
- Лента постов по подпискам (DESC)
- Личная лента

## Нефункциональные требования

- DAU — 10 000 000
- География — страны СНГ
- Система должна быть очень надёжной
- Мобильные устройства + браузер


## API
    getFeed(params)
    search(query: Порту)
    CRUDPost(params)
    CRUDCommet(params)
    addReaction(params)
    removeReaction(params)
    subscribe(params)
    unsubcribe(params)


    


## Данные для расчёта трафика

### Media (S3 + CDN)

- 2 MB — максимальный размер - только при открытии фотографии 
- 200 KB — максимальный размер preview
- 3 фото на пост


### Posts

    id UUID 16 B
    user_id UUID 16 B
    text TEXT 0.8 KB
    location 32 B // PostGIS
    likes_count int 4 B
    dislikes_count int 4 B
    
    ~1 KB

### Comments

    id UUID 16 B
    user_id UUID 16 B
    post_id UUID 16 B
    text TEXT 0.4 KB
    
    ~0.5 KB

### Reactions

    id UUID 16 B
    user_id UUID 16 B
    post_id UUID 16 B
    type enum 4 B
    ~100 B

## Поведение пользователей

- Просматривает 50 постов в день
- Создаёт 0.1 постов в день
- Загружаем по 10 постов в ленту
- 3 фотографии на пост
- Пишет 1 комментарий в день
- Читает 50 комментариев в день
- Комментарии загружаются по 10 штук
- Ставит 5 реакций в день

## Расчёт нагрузки

### Media (S3 + CDN)

    avg_requests_per_day (read) = 50 posts * 3 photo = 150
    RPS(read) = 10000000 * 150 / 86400 = 17361 ~ 18000

    avg_requests_per_day (write) = 0.1 request * 3 photo = 0.3
    RPS(write) = 10000000 * 0.3 / 86400 = 34.7 ~ 35

    Traffic(read) = 18000 * 200 KB (preview) = 3.6 GB/s
    Traffic(write) = 35 * 2 MB (full size) = 70 MB/s

    Capacity = 70 MB/s * 365 * 86400 = 2208 TB
    Disks_for_capacity = 2208 / 32 TB (hdd) = 69
    Disks_for_capacity = 2208 / 100 TB (ssd sata) = 23

### Posts

    avg_requests_per_day (read) = 50 / 10 = 5
    RPS(read) = 10000000 * 5 / 86400 = 578.7 ~ 600

    avg_requests_per_day (write) = 0.1
    RPS(write) = 10000000 * 0.1 / 86400 = 11.57 ~ 12

    avg_response_size = 1 KB * 10 = 10 KB

    Traffic(read) = 600 * 10 KB = 6 MB/s
    Traffic(write) = 12 * 1 KB = 12 KB/s


    Capacity = 12 MB/s * 365 * 86400 = 379 TB
    Disks_for_capacity = 379 / 32 TB (hdd) = 12
    Disks_for_capacity = 379 / 100 TB (ssd sata) = 4

### Comments

    avg_requests_per_day (read) = 50 / 10 = 5
    RPS(read) = 10000000 * 5 / 86400 = 578.7 ~ 600

    avg_requests_per_day (write) = 1
    RPS(write) = 10000000 / 86400 = 115.74 ~ 116

    avg_response_size = 0.5 KB * 10 = 5 KB

    Traffic(read) = 600 * 5 KB = 3 MB/s
    Traffic(write) = 116 * 0.5 KB = 58 KB/s ~ 60 KB/s

    Capacity = 60 KB/s * 365 * 86400 = 2 TB
    Disks_for_capacity = 2 / 32 TB (hdd) = ~1
    Disks_for_capacity = 2 / 100 TB (ssd sata) = ~1


### Reactions
    вместо чтения счетчик
    avg_requests_per_day (write) = 5
    RPS(write) = 10000000 * 5 / 86400 = 578.7 ~ 600

    avg_response_size = 100 B
    Trafic(write) = 600 * 100 B = 60 KB/s

    Capacity = 60 KB/s * 365 * 86400 = 2 TB
    Disks_for_capacity = 2 / 32 TB (hdd) = ~1
    Disks_for_capacity = 2 / 100 TB (ssd sata) = ~1
