class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final ScrollController _controller = ScrollController();

  List<int> items = List.generate(20, (index) => index);
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    _controller.addListener(() {
      if (_controller.position.pixels ==
              _controller.position.maxScrollExtent &&
          !isLoading) {
        loadMore();
      }
    });
  }

  Future<void> loadMore() async {
    setState(() => isLoading = true);

    await Future.delayed(const Duration(seconds: 2));

    final start = items.length;

    setState(() {
      items.addAll(
        List.generate(20, (index) => start + index),
      );
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: _controller,
      itemCount: items.length + (isLoading ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == items.length) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return ListTile(
          title: Text("Item ${items[index]}"),
        );
      },
    );
  }
}