defmodule EfficientSortTest do
  use ExUnit.Case

  alias EfficientSort.Node

  # Casos de prueba de 08_Efficient_Sort.md: 11 filas de la tabla. Las filas con
  # varias entradas se expanden a un par (entrada, esperada) por sub-caso.
  #
  # Elixir es inmutable: quick/heap/merge/rojo-negro devuelven una lista nueva y
  # la entrada no cambia. La entrada ausente (`absent`) se representa con `nil`,
  # distinto de la lista vacía presente `[]`.

  @sort_cases [
    {"unordered sequence", [12, 11, 13, 5, 6, 7], [5, 6, 7, 11, 12, 13]},
    {"sequence with duplicates", [4, 10, 3, 5, 1, 4], [1, 3, 4, 4, 5, 10]},
    {"all equal", [5, 5, 5], [5, 5, 5]},
    {"ascending", [1, 2, 3, 4, 5], [1, 2, 3, 4, 5]},
    {"reverse-ordered sequence", [9, 8, 7, 6, 5, 4], [4, 5, 6, 7, 8, 9]},
    {"odd sized sequence", [3, 1, 2], [1, 2, 3]},
    {"even sized sequence", [4, 2, 1, 3], [1, 2, 3, 4]},
    {"sequence with negatives", [0, -5, 7, -2, 3], [-5, -2, 0, 3, 7]},
    {"two elements unordered", [2, 1], [1, 2]},
    {"two elements ordered", [1, 2], [1, 2]},
    {"two elements equal", [1, 1], [1, 1]},
    {"repeated negatives", [-1, 0, -1], [-1, -1, 0]},
    {"single element", [1], [1]},
    {"empty sequence", [], []}
  ]

  @algorithms [
    quick_sort: :quick_sort,
    merge_sort: :merge_sort,
    heap_sort: :heap_sort,
    red_black_tree_sort: :red_black_tree_sort
  ]

  # Llamada dinámica: evita que el compilador infiera tipos del contrato aún vacío.
  defp es(name, args \\ []), do: apply(EfficientSort, name, args)

  @heap_inputs [
    {"unordered even", [12, 11, 13, 5, 6, 7]},
    {"duplicates odd", [4, 10, 3, 5, 1, 4, 4]},
    {"reverse", [9, 8, 7, 6, 5, 4]},
    {"negatives odd", [0, -5, 7, -2, 3]},
    {"all equal", [5, 5, 5]},
    {"two elements", [2, 1]},
    {"single element", [1]},
    {"empty", []}
  ]

  @tree_inputs [
    {"left rotation", [1, 2]},
    {"right rotation and colors", [3, 2, 1]},
    {"combined rotations", [3, 1, 2]},
    {"propagation", [1, 2, 3, 4, 5, 6, 7]},
    {"propagation reversed", [7, 6, 5, 4, 3, 2, 1]},
    {"counts", [2, 2, 1, 3, 2]}
  ]

  for {name, fun} <- @algorithms do
    describe "#{name}" do
      test "sorts every specification case preserving length and frequencies" do
        for {case_name, standard_input, standard_output} <- @sort_cases do
          input_copy = standard_input
          result = es(unquote(fun), [standard_input])

          assert is_list(result),
                 "#{unquote(name)} should return a sequence in the #{case_name} case"

          assert result == standard_output,
                 "#{unquote(name)} should sort the #{case_name} case"

          assert length(result) == length(standard_input),
                 "#{unquote(name)} should keep the length in the #{case_name} case"

          assert Enum.frequencies(result) == Enum.frequencies(standard_input),
                 "#{unquote(name)} should keep the frequencies in the #{case_name} case"

          assert standard_input == input_copy,
                 "#{unquote(name)} should not alter the input in the #{case_name} case"
        end
      end

      test "returns absent for absent input, distinct from empty, [0] and [-1]" do
        fun = fn input -> es(unquote(fun), [input]) end

        assert fun.(nil) == nil,
               "#{unquote(name)} should return absent for absent input"

        assert fun.([]) == [],
               "#{unquote(name)} should return a present empty sequence for []"

        assert fun.([0]) == [0], "#{unquote(name)} should return [0] for [0]"
        assert fun.([-1]) == [-1], "#{unquote(name)} should return [-1] for [-1]"
        assert fun.([]) != nil, "#{unquote(name)} should keep empty distinct from absent"
      end
    end
  end

  # --- Heap: invariantes con helpers de inspección (Vía B) ---

  defp heap_property?(arr, n) do
    t = List.to_tuple(arr)

    Enum.all?(1..(n - 1)//1, fn child ->
      elem(t, div(child - 1, 2)) >= elem(t, child)
    end)
  end

  defp swap(arr, i, j) do
    t = List.to_tuple(arr)
    a = elem(t, i)
    b = elem(t, j)
    t |> put_elem(i, b) |> put_elem(j, a) |> Tuple.to_list()
  end

  defp check_extraction_state(arr, active, label) do
    {prefix, suffix} = Enum.split(arr, active)

    assert heap_property?(arr, active),
           "heap should keep parent >= children with #{active} active in #{label}"

    assert suffix == Enum.sort(suffix),
           "heap should keep a sorted suffix with #{active} active in #{label}"

    if prefix != [] and suffix != [] do
      assert Enum.max(prefix) <= Enum.min(suffix),
             "heap should keep prefix values <= suffix values with #{active} active in #{label}"
    end
  end

  describe "heap invariants" do
    test "heap_build yields a max-heap with the same elements" do
      for {label, standard_input} <- @heap_inputs do
        input_copy = standard_input
        heap = es(:heap_build, [standard_input])

        assert is_list(heap), "heap_build should return a sequence in the #{label} case"

        assert length(heap) == length(standard_input),
               "heap_build should keep the length in the #{label} case"

        assert Enum.sort(heap) == Enum.sort(standard_input),
               "heap_build should keep the elements in the #{label} case"

        assert heap_property?(heap, length(heap)),
               "heap_build should satisfy parent >= children in the #{label} case"

        assert standard_input == input_copy,
               "heap_build should not alter the input in the #{label} case"
      end
    end

    test "heap_build returns absent for absent input" do
      assert es(:heap_build, [nil]) == nil,
             "heap_build should return absent for absent input"
    end

    test "invariants hold after build and after each extraction" do
      for {label, standard_input} <- @heap_inputs do
        n = length(standard_input)
        heap = es(:heap_build, [standard_input])
        assert is_list(heap), "heap_build should return a sequence in the #{label} case"
        check_extraction_state(heap, n, label)

        final =
          Enum.reduce((n - 1)..1//-1, heap, fn last, acc ->
            swapped = swap(acc, 0, last)
            next = es(:sift_down, [swapped, last, 0])
            assert is_list(next), "sift_down should return a sequence in the #{label} case"
            check_extraction_state(next, last, label)
            next
          end)

        assert final == Enum.sort(standard_input),
               "heap extraction should leave the sorted sequence in the #{label} case"
      end
    end

    test "sift_down returns absent for invalid bounds" do
      arr = [1, 2, 3]

      for {n, root} <- [{4, 0}, {-1, 0}, {3, -1}, {3, 3}, {2, 2}, {0, 0}] do
        assert es(:sift_down, [arr, n, root]) == nil,
               "sift_down n=#{n} root=#{root} should return absent for invalid bounds"
      end

      assert arr == [1, 2, 3],
             "sift_down should not alter the sequence on invalid bounds"

      assert es(:sift_down, [nil, 0, 0]) == nil,
             "sift_down should return absent for absent input"
    end

    test "sift_down restores the heap at the root" do
      broken = [1, 9, 8, 5, 6, 7]
      repaired = es(:sift_down, [broken, 6, 0])
      assert is_list(repaired), "sift_down should return a sequence"

      assert Enum.sort(repaired) == Enum.sort(broken),
             "sift_down should keep the elements"

      assert heap_property?(repaired, 6),
             "sift_down should restore parent >= children from the root"

      only_left = es(:sift_down, [[1, 5, 2, 4, 3, 0], 6, 0])
      assert is_list(only_left), "sift_down should return a sequence"

      assert heap_property?(only_left, 6),
             "sift_down should handle a node with only a left child"
    end
  end

  # --- Árbol rojo-negro (LLRB): invariantes leídas del snapshot ---

  defp black_height(nil, _lo, _hi), do: 1

  defp black_height(%Node{} = node, lo, hi) do
    assert node.key > lo and node.key < hi,
           "red-black tree should keep BST order within ancestor bounds at key #{node.key}"

    assert node.count > 0, "red-black tree should keep positive counts at key #{node.key}"

    if node.color == :red do
      assert node_color(node.left) != :red and node_color(node.right) != :red,
             "red-black tree should have no red-red links at key #{node.key}"
    end

    assert node_color(node.right) != :red,
           "red-black tree should have no red right links at key #{node.key}"

    left = black_height(node.left, lo, node.key)
    right = black_height(node.right, node.key, hi)

    assert left == right,
           "red-black tree should keep equal black height at key #{node.key}"

    left + if(node.color == :black, do: 1, else: 0)
  end

  defp node_color(nil), do: :black
  defp node_color(%Node{color: color}), do: color

  defp count_sum(nil), do: 0
  defp count_sum(%Node{} = node), do: node.count + count_sum(node.left) + count_sum(node.right)

  defp check_tree(tree, inserted, label) do
    root = es(:rb_snapshot, [tree])

    if root != nil do
      assert root.color == :black,
             "red-black tree should have a black root after #{inserted} insertions in #{label}"
    end

    assert root == nil or is_struct(root, Node),
           "rb_snapshot should return a node or absent after #{inserted} insertions in #{label}"

    black_height(root, -1_000_000_000, 1_000_000_000)

    assert count_sum(root) == inserted,
           "red-black tree counts should sum to #{inserted} insertions in #{label}"
  end

  describe "red-black tree invariants" do
    test "empty tree has no root and no keys" do
      tree = es(:rb_empty)

      assert es(:rb_snapshot, [tree]) == nil,
             "rb_empty should have an absent root"

      assert es(:rb_to_sequence, [tree]) == [],
             "rb_empty should emit an empty sequence"
    end

    test "invariants hold after each completed insertion" do
      for {label, standard_input} <- @tree_inputs do
        {tree, _} =
          Enum.reduce(standard_input, {es(:rb_empty), 0}, fn value, {acc, count} ->
            next = es(:rb_insert, [acc, value])
            check_tree(next, count + 1, label)
            {next, count + 1}
          end)

        assert es(:rb_to_sequence, [tree]) == Enum.sort(standard_input),
               "rb_to_sequence should emit keys in order with counts in the #{label} case"
      end
    end

    test "insertion preserves the previous tree" do
      before = es(:rb_insert, [es(:rb_empty), 5])
      snapshot_before = es(:rb_snapshot, [before])
      _after = es(:rb_insert, [before, 3])

      assert es(:rb_snapshot, [before]) == snapshot_before,
             "rb_insert should not alter the original tree"
    end

    test "duplicates increase the count of a single node" do
      tree =
        Enum.reduce([2, 2, 1, 3, 2], es(:rb_empty), &es(:rb_insert, [&2, &1]))

      root = es(:rb_snapshot, [tree])
      assert is_struct(root, Node), "rb_snapshot should return the root node"

      assert root.key == 2 and root.count == 3,
             "red-black tree should keep one node with count 3 for repeated key 2"
    end
  end
end
