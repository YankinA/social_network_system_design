Table users {
  id uuid [primary key]
  username varchar
  created_at timestamp
}

Table follows {
  following_user_id uuid [not null]
  followed_user_id uuid [not null]
  created_at timestamp
}

Table posts {
  id  uuid [primary key]
  text text [note: 'Content of the post']
  user_id uuid [not null]
  location "geography(Point,4326)" [not null]
  likes_count integer [not null, default: 0]
dislikes_count integer [not null, default: 0]
  created_at timestamp
}

Table photos {
  id  uuid [primary key]
  post_id uuid [default: null]
  origin_key uuid [not null]
  preview_key uuid [not null]
  postion integer
}

Table comments {
  id  uuid [primary key]
  text text [note: 'Content of the post']
  user_id uuid [not null]
  post_id uuid [not null]
  created_at timestamp
}

Table reactions {
  id  uuid [primary key]
  user_id uuid [not null]
  post_id uuid [not null]
  type reaction_type
  created_at timestamp
}

Enum reaction_type {
  like
  dislike
}

table Places {
  id  uuid [primary key]
  name text [not null]
  boundary "geography(MultiPolygon,4326)" [not null]
}

Ref user_posts: posts.user_id ?> users.id // many-to-one

Ref user_comments: comments.user_id ?> users.id // many-to-one

Ref post_comments: comments.post_id ?> posts.id // many-to-one

Ref post_photos: photos.post_id ?>? posts.id // many-to-one

Ref post_reactions: reactions.post_id ?> posts.id // many-to-one

Ref: users.id <? follows.following_user_id

Ref: users.id <? follows.followed_user_id

Ref: reactions.user_id > users.id
