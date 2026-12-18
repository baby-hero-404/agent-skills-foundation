package catalog

// Item is a product shown in the shop.
type Item struct {
	Name string
	Tags []string
}

var defaultTags = make([]string, 0, 8)

func init() {
	defaultTags = append(defaultTags, "new", "sale")
}

// NewItem returns an item with the default tags followed by extra.
func NewItem(name string, extra ...string) Item {
	return Item{Name: name, Tags: append(defaultTags, extra...)}
}
