defmodule EfficientSort do
  @moduledoc """
  Ordenacion eficiente sobre listas: quick, merge, heap y arbol rojo-negro.

  Contrato: las cuatro ordenaciones son puras. Reciben una lista y devuelven
  otra nueva, sin tocar la de entrada. `nil` es la secuencia ausente y `[]` la
  presente y vacia, de modo que se distinguen.

  Superficie de prueba (no es API de dominio): `heap_build/1` y `sift_down/3`
  permiten leer las invariantes del heap, y `rb_empty/0`, `rb_insert/2`,
  `rb_to_sequence/1` y `rb_snapshot/1` las del arbol LLRB. `sift_down` exige
  `0 <= root < n <= length(arr)`.
  """

  defmodule Node do
    @enforce_keys [:key, :count, :color]
    defstruct [:key, :count, :color, :left, :right]

    @type t :: %__MODULE__{
            key: integer(),
            count: pos_integer(),
            color: :red | :black,
            left: t() | nil,
            right: t() | nil
          }
  end

  @type sequence :: [integer()]
  @opaque rb_tree :: Node.t() | nil

  @doc """
  Ordena con el pivote central del pseudocodigo y particion en tres grupos, de
  modo que los iguales al pivote no se comparan otra vez. `nil` es ausencia.
  """
  @spec quick_sort(sequence() | nil) :: sequence() | nil
  def quick_sort(nil), do: nil
  def quick_sort(list), do: quick_help(list)

  defp quick_help([]), do: []
  defp quick_help([only]), do: [only]

  defp quick_help(list) do
    pivot = Enum.at(list, div(length(list), 2))

    {less, equal, greater} =
      Enum.reduce(list, {[], [], []}, fn x, {l, e, g} ->
        cond do
          x < pivot -> {[x | l], e, g}
          x > pivot -> {l, e, [x | g]}
          true -> {l, [x | e], g}
        end
      end)

    quick_help(less) ++ equal ++ quick_help(greater)
  end

  defp merge([], right), do: right
  defp merge(left, []), do: left

  defp merge([hl | tl], [hr | tr]) do
    if hl <= hr do
      [hl | merge(tl, [hr | tr])]
    else
      [hr | merge([hl | tl], tr)]
    end
  end

  @doc """
  Ordena por mezcla estable: parte en `div(n, 2)`, ordena mitades y mezcla. El
  tramo izquierdo gana los empates. `nil` es ausencia.
  """
  @spec merge_sort(sequence() | nil) :: sequence() | nil
  def merge_sort(nil), do: nil
  def merge_sort([]), do: []
  def merge_sort([x]), do: [x]

  def merge_sort(list) do
    {left, right} = Enum.split(list, div(length(list), 2))
    merge(merge_sort(left), merge_sort(right))
  end

  defp swap(list, i, j) do
    t = List.to_tuple(list)
    a = elem(t, i)
    b = elem(t, j)
    t |> put_elem(i, b) |> put_elem(j, a) |> Tuple.to_list()
  end

  defp find_largest(list, n, i) do
    t = List.to_tuple(list)
    left = 2 * i + 1
    right = left + 1
    largest = if left < n and elem(t, left) > elem(t, i), do: left, else: i
    if right < n and elem(t, right) > elem(t, largest), do: right, else: largest
  end

  defp sift_down_impl(list, n, root) do
    largest = find_largest(list, n, root)

    if largest != root do
      list |> swap(root, largest) |> sift_down_impl(n, largest)
    else
      list
    end
  end

  @doc """
  Restaura la propiedad de max-heap en las `n` primeras posiciones desde
  `root`; exige `0 <= root < n <= length(arr)`. `nil` es ausencia.
  """
  @spec sift_down(sequence() | nil, integer(), integer()) :: sequence() | nil
  def sift_down(nil, _n, _root), do: nil
  def sift_down(list, n, root), do: sift_down_impl(list, n, root)

  @doc """
  Construye un max-heap bottom-up, de `div(n, 2) - 1` hasta 0. Una lista de
  longitud menor o igual a 1 ya es un heap valido. `nil` es ausencia.
  """
  @spec heap_build(sequence() | nil) :: sequence() | nil
  def heap_build(nil), do: nil

  def heap_build(list) do
    n = length(list)

    if n <= 1 do
      list
    else
      Enum.reduce((div(n, 2) - 1)..0//-1, list, fn i, acc -> sift_down_impl(acc, n, i) end)
    end
  end

  defp extract_all(list, 1), do: list

  defp extract_all(list, n) do
    swapped = swap(list, 0, n - 1)
    sifted = sift_down(swapped, n - 1, 0)
    extract_all(sifted, n - 1)
  end

  @doc """
  Ordena con el max-heap y devuelve una lista nueva: el maximo pasa al final del
  tramo activo y el sufijo queda ordenado. `nil` es ausencia.
  """
  @spec heap_sort(sequence() | nil) :: sequence() | nil
  def heap_sort(nil), do: nil

  def heap_sort(list) do
    n = length(list)
    heap = heap_build(list)

    if n <= 1 do
      heap
    else
      extract_all(heap, n)
    end
  end

  # --- Arbol rojo-negro LLRB 2-3 -------------------------------------------
  # El color describe el enlace entrante. El arbol es un valor inmutable: cada
  # reparacion construye nodos nuevos y devuelve la raiz, asi que la version
  # anterior sigue intacta.

  @doc """
  Arbol vacio. En Elixir `rb_tree` es `Node.t() | nil`, de modo que el arbol
  vacio y el ausente coinciden en `nil`; la distincion con una secuencia
  ausente la mantiene cada ordenacion en su propia entrada.
  """
  @spec rb_empty() :: rb_tree()
  def rb_empty, do: nil

  @doc """
  Devuelve la raiz y sus descendientes sin copiarlos: el arbol es inmutable y
  el llamador no puede mutarlo.
  """
  @spec rb_snapshot(rb_tree()) :: Node.t() | nil
  def rb_snapshot(tree), do: tree

  defp new_red(key) do
    %Node{key: key, count: 1, color: :red, left: nil, right: nil}
  end

  defp blacken(%Node{} = node), do: %Node{node | color: :black}

  defp is_red(nil), do: false
  defp is_red(%Node{color: :red}), do: true
  defp is_red(%Node{}), do: false

  defp opposite(:red), do: :black
  defp opposite(:black), do: :red

  # is_red(left) and is_red(left.left), sin desreferenciar un hijo ausente.
  defp left_left_red?(%Node{left: %Node{} = left}) do
    is_red(left) and is_red(left.left)
  end

  defp left_left_red?(_node), do: false

  # llrb_rotate_left: child = node.right; node.right = child.left;
  # child.left = node; child.color = node.color; node.color = rojo.
  # Precondicion: el hijo derecho existe (la regla de insercion lo garantiza).
  defp rotate_left(%Node{right: %Node{} = child} = node) do
    %Node{child | left: %Node{node | right: child.left, color: :red}, color: node.color}
  end

  # llrb_rotate_right: espejo de la rotacion izquierda.
  defp rotate_right(%Node{left: %Node{} = child} = node) do
    %Node{child | right: %Node{node | left: child.right, color: :red}, color: node.color}
  end

  # llrb_flip_colors: el nodo y sus dos hijos alternan color; la insercion
  # garantiza que ambos hijos existen y son rojos.
  defp flip_colors(%Node{left: %Node{} = l, right: %Node{} = r} = node) do
    %Node{
      node
      | color: opposite(node.color),
        left: %Node{l | color: opposite(l.color)},
        right: %Node{r | color: opposite(r.color)}
    }
  end

  # Las tres reglas se aplican en orden, porque una rotacion puede exponer la
  # siguiente; cada una inspecciona el nodo que devolvio la anterior.
  defp repair(%Node{} = node) do
    node = if is_red(node.right) and not is_red(node.left), do: rotate_left(node), else: node
    node = if left_left_red?(node), do: rotate_right(node), else: node

    if is_red(node.left) and is_red(node.right) do
      flip_colors(node)
    else
      node
    end
  end

  # llrb_insert: un duplicado solo incrementa count. La raiz devuelta puede ser
  # roja, asi que la insercion completa la ennegrece.
  defp insert(nil, value), do: new_red(value)

  defp insert(%Node{} = node, value) do
    node =
      cond do
        value < node.key -> %Node{node | left: insert(node.left, value)}
        value > node.key -> %Node{node | right: insert(node.right, value)}
        true -> %Node{node | count: node.count + 1}
      end

    repair(node)
  end

  @doc """
  Insercion completa: repara el arbol por el camino recorrido y pinta la raiz de
  negro, sin mutar el arbol recibido.
  """
  @spec rb_insert(rb_tree(), integer()) :: rb_tree()
  def rb_insert(tree, value), do: tree |> insert(value) |> blacken()

  @doc """
  Emite las claves en orden, cada una repetida `count` veces. La construccion es
  lineal (O(n)); un arbol vacio emite `[]`.
  """
  @spec rb_to_sequence(rb_tree()) :: sequence()
  def rb_to_sequence(tree), do: emit(tree, [])

  defp emit(nil, acc), do: acc

  defp emit(%Node{} = node, acc) do
    acc = emit(node.right, acc)
    acc = prepend_key(acc, node.key, node.count)
    emit(node.left, acc)
  end

  defp prepend_key(acc, _key, 0), do: acc
  defp prepend_key(acc, key, count), do: prepend_key([key | acc], key, count - 1)

  @doc """
  Inserta cada clave en un arbol LLRB y emite el recorrido in-order. `nil` es
  ausencia y devuelve `nil`.
  """
  @spec red_black_tree_sort(sequence() | nil) :: sequence() | nil
  def red_black_tree_sort(nil), do: nil

  def red_black_tree_sort(list) do
    list
    |> Enum.reduce(nil, fn value, tree -> rb_insert(tree, value) end)
    |> rb_to_sequence()
  end
end
