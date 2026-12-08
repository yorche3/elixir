# Efficient Sort — Elixir

Implementación de la especificación [08 — Efficient Sort](../../../../docs/core/algorithms/08_Efficient_Sort.md) en **Elixir**, con un enfoque manual y minimalista.

**ES:** El módulo implementa `quick_sort/1`, `merge_sort/1`, `heap_sort/1` y `red_black_tree_sort/1` sobre listas inmutables, con un proyecto Mix y la suite ExUnit. Las cuatro ordenaciones son puras: reciben una lista y devuelven una lista nueva sin tocar la de entrada. `nil` es la secuencia ausente y `[]` la presente y vacía.

**EN:** The module implements `quick_sort/1`, `merge_sort/1`, `heap_sort/1`, and `red_black_tree_sort/1` over immutable lists, with a Mix project and an ExUnit suite. All four sorts are pure: they take a list and return a new list without touching the input. `nil` is the absent sequence and `[]` the present empty one.

---

## 📂 Archivos y estructura / Files & Structure

| Archivo / Directory | Propósito / Purpose |
|---|---|
| `lib/efficient_sort.ex` | Módulo `EfficientSort` con las cuatro operaciones, la superficie de prueba y el nodo `Node` anidado / `EfficientSort` module with the four operations, the test surface and the nested `Node` struct |
| `test/efficient_sort_test.exs` | Suite ExUnit: 17 tests sobre ordenamiento, ausencia, invariantes de heap y árbol / ExUnit suite: 17 tests over sorting, absence, heap and tree invariants |
| `test/test_helper.exs` | `ExUnit.start()` / ExUnit bootstrap |
| `mix.exs` | Manifiesto del proyecto `:efficient_sort` (`EfficientSort.MixProject`) / project manifest |
| `.formatter.exs` | Entradas de `mix format` (`mix`, `config`, `lib`, `test`) / formatter inputs |
| `.gitignore` | Excluye `_build/`, `deps/`, `cover/`, `doc/`, `tmp/` y artefactos / ignored artifacts |

**Nota de desviación / Deviation note:** La especificación propone `src/efficient_sort.ext` y `test/efficient_sort_test.ext`. El layout real es el de un proyecto Mix (`lib/`, `test/`, `mix.exs`), con el nodo `Node` anidado dentro del módulo; se declara aquí y en _Adaptaciones idiomáticas_.

## 🛠️ Enfoque y construcción / Approach & Build

**ES:** El proyecto parte de `mix new efficient_sort --module EfficientSort` (paso 4) y el andamiaje retiró la muestra `EfficientSort.hello`; el contrato y la suite se escribieron a mano. Los cuatro algoritmos, sus comparaciones y el árbol rojo-negro (LLRB 2-3) se implementan sin delegar en `Enum.sort` ni en bibliotecas de ordenamiento. El heap usa un `:array` de Erlang como almacenamiento plano; el árbol es un valor inmutable con nodos `%Node{}` propios.

**EN:** The project starts from `mix new efficient_sort --module EfficientSort` (step 4) and the scaffold removed the `EfficientSort.hello` sample; the contract and suite were written by hand. The four algorithms, their comparisons and the red-black tree (2-3 LLRB) are implemented without delegating to `Enum.sort` or sorting libraries. The heap uses an Erlang `:array` as flat storage; the tree is an immutable value with its own `%Node{}` nodes.

## 📄 Configuración clave / Key Configuration

`mix.exs` declara el proyecto `:efficient_sort` (módulo `EfficientSort.MixProject`), Elixir `~> 1.20`, `extra_applications: [:logger]` y **sin dependencias externas**. `.formatter.exs` limita las entradas de `mix format` a `mix`, `config`, `lib` y `test`. No se usa verificador adicional: el comando de formato es el del catálogo (`mix format --check-formatted`).

## 🚀 Compilación y ejecución / Build & Run

```bash
cd elixir/core/algorithms/efficient_sort
mix compile
mix test
mix format --check-formatted
# desde la raíz del monorepo / from the monorepo root (comando del catálogo / catalogue command)
bash scripts/data/elixir_test.sh
```

**Salida real / Actual output** (de la última ejecución `/ from the last run`):

```text
Running ExUnit with seed: 644776, max_cases: 32

.................
Finished in 0.1 seconds (0.00s async, 0.1s sync)

Result: 17 passed
glot: ExUnit: 17 passed, 0 failed, 0 skipped, 0 excluded
```

El verificador `mix format --check-formatted` no produce salida (exit 0). El acta completa, con el commit del submódulo, está en [`elixir.md`](../../../../docs/evidence/algorithms/efficient_sort/elixir.md).

## 🧠 Algoritmos y operaciones / Algorithms & Operations

| Operación / Operation | Entrada → salida / Input → output | Complejidad / Complexity | Notas / Notes |
|---|---|---|---|
| `quick_sort/1` | `list \| nil → list \| nil` | `O(n log n)` promedio, `O(n²)` peor / average, worst | Partición en tres grupos; devuelve lista nueva / three-group partition; new list |
| `merge_sort/1` | `list \| nil → list \| nil` | `O(n log n)` en todos los casos / all cases | Estable; nueva lista, `O(n)` auxiliar / stable; new list, `O(n)` auxiliary |
| `heap_sort/1` | `list \| nil → list \| nil` | `O(n log² n)` con `:array` / with `:array` | Max-heap plano sobre `:array`; nueva lista / flat max-heap on `:array`; new list |
| `red_black_tree_sort/1` | `list \| nil → list \| nil` | `O(n log d)` construir + `O(n)` emitir / build + emit | LLRB persistente con contador; nueva lista / persistent counted LLRB; new list |
| `heap_build/1` *(superficie de prueba / test surface)* | `list \| nil → list \| nil` | `O(n log² n)` | Construcción bottom-up; `nil` si inválida / bottom-up build; `nil` if invalid |
| `sift_down/3` *(superficie de prueba / test surface)* | `list \| nil, n, root → list \| nil` | `O(log² n)` | Valida `0 <= root < n <= length`; `nil` si inválida / validates bounds; `nil` if invalid |
| `rb_empty/0`, `rb_insert/2`, `rb_to_sequence/1`, `rb_snapshot/1` *(superficie de prueba / test surface)* | `rb_tree → …` | — | Árbol inmutable y snapshots de solo lectura / immutable tree and read-only snapshots |

**ES:** **Quick** elige el pivote en el índice central y reparte en `less`, `equal` y `greater`, de modo que los iguales no vuelven a compararse; las partes se ordenan recursivamente y se concatenan. Es la variante de tres grupos sobre listas inmutables (guía §3.3): tamaño, acceso al medio y concatenación cuestan `O(n)`, y las partes equilibradas dan `O(n log n)` promedio. Ejemplo: `[12, 11, 13, 5, 6, 7]` termina en `[5, 6, 7, 11, 12, 13]`.

**EN:** **Quick** picks the middle-index pivot and partitions into `less`, `equal`, and `greater`, so equal values are not compared again; parts are sorted recursively and concatenated. This is the three-group variant over immutable lists (guide §3.3): size, middle access, and concatenation cost `O(n)`, and balanced parts give `O(n log n)` average. Example: `[12, 11, 13, 5, 6, 7]` ends as `[5, 6, 7, 11, 12, 13]`.

**ES:** **Merge** parte por `div(n, 2)`, ordena las mitades y las fusiona consumiendo cabezas; el tramo izquierdo gana los empates, así que la fusión es estable. **Heap** construye un max-heap plano bottom-up (`i = n/2 - 1 … 0`) y extrae el máximo intercambiándolo con el final del tramo activo; la invariante es «prefijo heap, sufijo ordenado y todo valor del prefijo `<=` todo valor del sufijo». El almacenamiento es un `:array` de Erlang: cada `get`/`set` cuesta `O(log n)`, por lo que un descenso cuesta `O(log² n)` y construir o extraer todo, `O(n log² n)`; la conversión lista↔`:array` cuesta `O(n)` por llamada pública.

**EN:** **Merge** splits by `div(n, 2)`, sorts the halves and merges them by consuming heads; the left run wins ties, so merging is stable. **Heap** builds a flat bottom-up max-heap (`i = n/2 - 1 … 0`) and extracts the maximum by swapping it with the end of the active range; the invariant is “heap prefix, sorted suffix, every prefix value `<=` every suffix value.” Storage is an Erlang `:array`: each `get`/`set` costs `O(log n)`, so a descent costs `O(log² n)` and building or extracting everything costs `O(n log² n)`; list↔`:array` conversion costs `O(n)` per public call.

**ES:** **Rojo-negro** es LLRB 2-3 persistente: se inserta en rojo, se repara con rotaciones (derecha roja a la izquierda, dos rojos izquierdos a la derecha) y cambio de colores, y se pinta negra la raíz al cerrar la inserción. Cada clave distinta es un `%Node{}` con `count`; un duplicado solo incrementa el contador. El recorrido in-order emite cada clave `count` veces con construcción lineal. Ejemplo: insertar `1` y `2` deja raíz negra `2` con hijo izquierdo rojo `1`; reinsertar `2` solo sube su contador.

**EN:** **Red-black** is persistent 2-3 LLRB: insert red, repair with rotations (red-right to the left, two red-lefts to the right) and color flips, and blacken the root when insertion completes. Each distinct key is a `%Node{}` with `count`; a duplicate only increments the counter. In-order traversal emits each key `count` times with linear construction. Example: inserting `1` and `2` leaves black root `2` with red left child `1`; reinserting `2` only bumps its counter.

## 🧩 Decisiones de diseño / Design decisions

| Decisión / Decision | Alternativa considerada / Alternative | Razón / Reason |
|---|---|---|
| Las cuatro operaciones devuelven una lista nueva | Mutar en el sitio / mutate in place | Elixir es inmutable; copiar el contenedor cumple el contrato V2 sin efectos laterales / Elixir is immutable; copying the container meets the V2 contract with no side effects |
| `nil` = ausencia; `[]` = vacío presente | Centinela numérico / numeric sentinel | `nil` no colisiona con ningún entero y distingue vacío de ausente / `nil` cannot clash with an integer and separates empty from absent |
| Heap sobre `:array` | Lista con reconstrucción de tupla / list with tuple rebuild | El `:array` da `get`/`set` `O(log n)`, mejor coste verificable que reconstruir `O(n)` por intercambio (guía §5.3) / `:array` gives `O(log n)` updates, a better verified cost than `O(n)` per-exchange rebuild (guide §5.3) |
| Superficie de prueba pública (Vía B) | Acceso a internos / internal access | `test/` está separado; los helpers de solo lectura permiten verificar invariantes / `test/` is separate; read-only helpers verify invariants |
| Partición en tres grupos | Hoare/Lomuto sobre listas / Hoare/Lomuto over lists | Los duplicados se resuelven en una sola partición; no se comparan de nuevo / duplicates resolve in one partition and are not compared again |

## 🔀 Adaptaciones idiomáticas / Idiomatic adaptations

| Especificación / Specification | Adaptación / Adaptation | Justificación / Justification |
|---|---|---|
| `absent` conceptual | `nil` para ausencia; `[]` para vacío presente / `nil` for absence; `[]` for present empty | Elixir no tiene nulos; `nil` es un átomo distinto de `[]` y de cualquier entero / Elixir has no nulls; `nil` is an atom distinct from `[]` and any integer |
| Quick/heap in-place (V1) | Devuelven una lista nueva, sin mutar la entrada / return a new list, input untouched | Listas inmutables: no hay escritura en el sitio; es la variante V2 funcional / immutable lists: no in-place writes; this is the functional V2 variant |
| Heap plano con acceso `O(1)` (array mutable) | Heap plano sobre `:array`, `get`/`set` `O(log n)`; coste real `O(n log² n)` / flat heap on `:array`, `get`/`set` `O(log n)`; real cost `O(n log² n)` | No hay array mutable con `O(1)`; se cuenta el coste de la adaptación persistente y no se atribuyen las cotas del array mutable (guía §5.3) / no `O(1)` mutable array; the persistent adaptation cost is counted and the mutable-array bounds are not claimed (guide §5.3) |
| Árbol con raíz propia y `rb_empty()` presente | `rb_tree = Node.t() \| nil`; el árbol vacío y el ausente coinciden en `nil` / empty and absent tree both `nil` | Elixir usa `nil` como ausencia; la distinción ausente/vacío de la secuencia la mantiene cada ordenación en su entrada / Elixir uses `nil` for absence; the absent/empty sequence distinction is kept by each sort on its input |
| Ubicación esperada `src/…` + `test/…` | `lib/efficient_sort.ex`, `test/efficient_sort_test.exs`, `mix.exs` | Layout de un proyecto Mix del repositorio / repository Mix project layout |

## 🚨 Indicadores de fallo / Failure indicators

| Operación / Operation | Situación de fallo / Failure situation | Indicador / Indicator | Ejemplo / Example |
|---|---|---|---|
| `quick_sort/1`, `merge_sort/1`, `heap_sort/1`, `red_black_tree_sort/1` | Entrada ausente / absent input | `nil` | `nil` |
| `heap_build/1` | Secuencia ausente / absent sequence | `nil`, sin mutar / no mutation | `nil` |
| `sift_down/3` | Secuencia ausente o `n`/`root` fuera de `0 <= root < n <= length` / absent sequence or out-of-range bounds | `nil`, sin mutar / no mutation | `nil` |
| `rb_snapshot/1` | Nodo ausente o árbol vacío / absent node or empty tree | `nil` | `nil` |
| `rb_to_sequence/1` | Árbol vacío o ausente / empty or absent tree | `[]` (árbol vacío emite vacío) / `[]` (empty tree emits empty) | `[]` |

**ES:** Ninguna operación usa códigos numéricos ni booleanos de éxito. `sift_down/3` valida los límites antes de operar y devuelve `nil` ante una llamada inválida, como exige la especificación.

**EN:** No operation uses numeric or boolean success codes. `sift_down/3` validates bounds before operating and returns `nil` for an invalid call, as the specification requires.

## ✅ Cobertura de pruebas / Test coverage

**ES:** La suite es una única suite ExUnit con 17 tests; cada test recorre sus fixtures con varias aserciones. Organización: `unidad/variante → casos → grupo lógico → runner` (`elixir_test.sh` vía `mix test`).

**EN:** The suite is a single ExUnit suite with 17 tests; each test loops over its fixtures with several assertions. Organisation: `unit/variant → cases → logical group → runner` (`elixir_test.sh` via `mix test`).

| Caso de la especificación / Specification case | Cubierto / Covered | Prueba / Test | Notas / Notes |
|---|---|:--:|---|
| Secuencia desordenada `[12,11,13,5,6,7]` | Sí / Yes | `describe` de cada algoritmo · «sorts every specification case…» | orden, longitud, frecuencias e inmutabilidad / order, length, frequencies, immutability |
| Secuencia con duplicados `[4,10,3,5,1,4]` | Sí / Yes | ídem / same | duplicados preservados / duplicates preserved |
| Todos iguales `[5,5,5]` | Sí / Yes | ídem / same | — |
| Ascendente `[1,2,3,4,5]` | Sí / Yes | ídem / same | ya ordenada / already sorted |
| Inversa `[9,8,7,6,5,4]` | Sí / Yes | ídem / same | — |
| Tamaño impar `[3,1,2]` y par `[4,2,1,3]` | Sí / Yes | ídem / same | dos subcasos / two sub-cases |
| Negativos `[0,-5,7,-2,3]` | Sí / Yes | ídem / same | incluye cero / includes zero |
| Dos elementos `[2,1]`, `[1,2]`, `[1,1]` | Sí / Yes | ídem / same | tres subcasos / three sub-cases |
| Negativos repetidos `[-1,0,-1]` | Sí / Yes | ídem / same | — |
| Un elemento `[1]` y vacía `[]` | Sí / Yes | ídem / same | vacío presente ≠ ausente / present empty ≠ absent |
| Entrada ausente | Sí / Yes | «returns absent for absent input, distinct from empty, [0] and [-1]» | distinto de `[]`, `[0]`, `[-1]` |
| Heap: `parent >= children` tras construir y cada extracción | Sí / Yes | grupo «heap invariants» | sufijo ordenado y `prefix <= suffix` |
| Heap: llamadas inválidas | Sí / Yes | «sift_down validates bounds and returns absent» | `nil`, sin mutación / no mutation |
| Árbol: `[1,2]`, `[3,2,1]`, `[3,1,2]`, `[1..7]`, `[7..1]`, `[2,2,1,3,2]` | Sí / Yes | grupo «red-black tree invariants» | invariantes tras cada inserción / invariants after each insert |
| Árbol vacío y persistencia | Sí / Yes | «empty tree…» y «insertion preserves the previous tree» | `rb_empty`, `rb_snapshot`, inmutabilidad |

## ⚠️ Limitaciones conocidas / Known limitations

| Limitación / Limitation | Impacto / Impact | Alternativa o plan / Workaround or plan |
|---|---|---|
| `heap_sort/1` cuesta `O(n log² n)`, no `O(n log n)`: el `:array` actualiza en `O(log n)` y hay conversión `O(n)` por llamada | Solo el rendimiento del heap; el resultado es correcto / only heap performance; the result is correct | Es el coste real de la adaptación persistente (guía §5.3); se declara y no se atribuyen las cotas del array mutable |
| Recursión sin TCO garantizado en quick, merge y árbol | Pila `O(log n)` promedio y `O(n)` en el peor caso / stack `O(log n)` average and `O(n)` worst | Adecuado al tamaño del módulo; un acumulador sería otro ejercicio / fine for the module size; an accumulator would be another exercise |
| `sift_down/3` es una base, no una cola de prioridad completa | No cubre inserción con restauración hacia arriba / no upward-restore insertion | Llave para ejercicios futuros / key for future exercises |

## 📝 Notas de implementación / Implementation Notes

**ES:** El heap mantiene el almacenamiento plano en un `:array` de Erlang y convierte lista↔`:array` una vez por llamada pública; por eso el coste se declara en `O(n log² n)`. El árbol LLRB es inmutable: cada repara-ción construye nodos nuevos y `rb_insert/2` devuelve una raíz nueva, de modo que la versión anterior sigue intacta; `rb_snapshot/1` solo devuelve la raíz, que el llamador no puede mutar. Los duplicados se guardan con `count` en un único `%Node{}`. `sift_down/3` comprueba `0 <= root < n <= length` antes de operar y devuelve `nil` si la llamada es inválida. La suite usa la Vía B (helpers públicos documentados como superficie de prueba) y llamada dinámica `apply/3` para no fijar tipos del contrato.

**EN:** The heap keeps flat storage in an Erlang `:array` and converts list↔`:array` once per public call, which is why its cost is declared as `O(n log² n)`. The LLRB tree is immutable: each repair builds new nodes and `rb_insert/2` returns a new root, leaving the previous version intact; `rb_snapshot/1` only returns the root, which the caller cannot mutate. Duplicates are stored with `count` in a single `%Node{}`. `sift_down/3` checks `0 <= root < n <= length` before operating and returns `nil` for an invalid call. The suite uses Path B (public helpers documented as test surface) and dynamic `apply/3` so it does not pin the contract's types.

**ES:** Este proyecto también está implementado en otros lenguajes. Explora el repositorio principal para consultar las demás versiones.

**EN:** This project is also implemented in other languages. Explore the main repository to see the other versions.

## 🔍 Checklist de validación / Validation checklist

- [x] **ES:** La suite nativa se ejecutó y su salida real está copiada en este README. / **EN:** The native suite ran and its real output is copied in this README.
- [x] **ES:** _Algoritmos y operaciones_ incluye explicación teórica e ejemplo razonado. / **EN:** _Algorithms & Operations_ includes theoretical explanation and a worked example.
- [x] **ES:** Cada caso de la especificación tiene su fila en _Cobertura de pruebas_. / **EN:** Every specification case has its row in _Test coverage_.
- [x] **ES:** Cada desviación del pseudocódigo, representación o ubicación está en _Adaptaciones idiomáticas_. / **EN:** Every deviation from pseudocode, representation, or expected location is in _Idiomatic adaptations_.
- [x] **ES:** Cada operación con fallo posible y coste real/mutabilidad está en _Indicadores de fallo_ y _Algoritmos y operaciones_. / **EN:** Every fallible operation and actual cost/mutability is in _Failure indicators_ and _Algorithms & Operations_.
- [x] **ES:** No hay rutas absolutas del autor, credenciales ni salidas inventadas. / **EN:** No author absolute paths, credentials, or invented outputs.
- [x] **ES:** Los enlaces relativos resuelven dentro del repositorio y el documento es bilingüe. / **EN:** Relative links resolve inside the repository and the document is bilingual.
- [x] **ES:** Ninguna sección repite en bloque lo que ya dice la especificación. / **EN:** No section copies the specification verbatim.

## 📚 Referencias / References

| Tipo / Kind | Referencia / Reference |
|---|---|
| Especificación / Specification | [`08_Efficient_Sort.md`](../../../../docs/core/algorithms/08_Efficient_Sort.md) |
| Guía por familias / Family guide | [`08_Efficient_Sort.md`](../../../../docs/implementations/08_Efficient_Sort.md) |
| Primera base del lenguaje / First language reference | `data_structures_basics` — [`README.md`](../data_structures_basics/README.md) |
| Segunda base del lenguaje / Second language reference | `numbers` — [`README.md`](../../foundations/numbers/README.md) |
| Acta de evidencia / Evidence record | [`elixir.md`](../../../../docs/evidence/algorithms/efficient_sort/elixir.md) |
| Guía de inicialización / Initialisation guide | [`00_Project_Initialization_Guide.md`](../../../../docs/core/00_Project_Initialization_Guide.md) |
| Adaptaciones idiomáticas / Idiomatic adaptations | [`AGENT_Template.md`](../../../../docs/AGENT_Template.md) |
| Validación de la documentación / Documentation validation | [`WORKFLOW.md`](../../../../docs/WORKFLOW.md) |
| Documentación oficial del lenguaje / Language official docs | [Elixir / ExUnit](https://hexdocs.pm/elixir/) |

