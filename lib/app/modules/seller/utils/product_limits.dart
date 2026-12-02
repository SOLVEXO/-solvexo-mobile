/// Photos per product and per variant. The API accepts up to 20 for both
/// (update-product DTO, create-variant DTO and products.service
/// `assertStringArray(images, maxItems: 20)`).
const int kMaxProductImages = 20;
