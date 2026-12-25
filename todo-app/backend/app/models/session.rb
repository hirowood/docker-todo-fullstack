# ログイン中の端末1台につき1行。行を消すと、その端末の Cookie は使えなくなる
class Session < ApplicationRecord
  LIFETIME = 14.days

  belongs_to :user

  scope :active, -> { where(created_at: LIFETIME.ago..) }
end
