class Overturemaps < Formula
  include Language::Python::Virtualenv

  desc "Python tools for interacting with Overture Maps data"
  homepage "https://overturemaps.org"
  url "https://files.pythonhosted.org/packages/0b/fd/d7b534c2facfdbacb996d5312576254445f1b6e9173ce89a65c038ac40da/overturemaps-2.2.1.tar.gz"
  sha256 "ecc79dc157d3115de1fd890ac778097db087ddc3f21425854fd053c5417f9cc4"
  license "MIT"
  head "https://github.com/OvertureMaps/overturemaps-py.git", branch: "main"

  bottle do
    manifest_sha256 "2852fc4e067b5481852e6f5dd826c3825246d3f9471e38235f8c8921e6f10058"
    sha256 cellar: :any, arm64_golden_gate: "f6f5f03aec9b92acfbe54927a1f72547e46a5fbabad93e495207c6d44c04d8cb"
    sha256 cellar: :any, arm64_tahoe:       "0a7e15bfb98e5c4050fd4279791aaed5d2bd800e3b8ff86161283f92ee316dbf"
    sha256 cellar: :any, arm64_sequoia:     "7f29cfcd0e147e3e37b8972d6cc27c1fa560fa36c4b1f4a5ea49f4c91c447393"
    sha256 cellar: :any, arm64_linux:       "e97f90bf4521d10e8ae11e006364ad48cae69ba881c8335d47c86e15b3e7d2ff"
    sha256 cellar: :any, x86_64_linux:      "394ede98845a040dd44b19bf49f785ec20d5b1e884a1a78a7cf68ca775f354da"
  end

  depends_on "cmake" => :build  # for pyarrow
  depends_on "ninja" => :build  # for pyarrow
  depends_on "rust" => :build   # for meteorjson
  depends_on "apache-arrow"
  depends_on "geos"             # for shapely
  depends_on "numpy"
  depends_on "python@3.15"

  on_linux do
    depends_on "patchelf" => :build # for pyarrow
  end

  pypi_packages exclude_packages: "numpy"

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d8/53/6f443c9a4a8358a93a6792e2acffb9d9d5cb0a5cfd8802644b7b1c9a02e4/colorama-0.4.6.tar.gz"
    sha256 "08695f5cb7ed6e0531a20572697297273c47b8cae5a63ffc6d6ed5c201be6e44"
  end

  resource "msgspec" do
    url "https://files.pythonhosted.org/packages/7b/72/c9d89595763e54800d2c136efadfb65c8ae789bc85b8a0c890358f967667/msgspec-0.23.0.tar.gz"
    sha256 "a0d57d3ca7734542eb6861e72d974ab051e6cf73ea6b01b263f77170593362be"
  end

  resource "pyarrow" do
    url "https://files.pythonhosted.org/packages/11/9a/a023d0eb0160adc7f84df95a81fc262a22dd59e07baaa2aa5e295dfd158b/pyarrow-27.0.0.tar.gz"
    sha256 "5566bb16fb1806a440641c263b24cbd1c64fcda29f5f0d4ee625aee3201c27e1"
  end

  resource "pyfiglet" do
    url "https://files.pythonhosted.org/packages/c8/e3/0a86276ad2c383ce08d76110a8eec2fe22e7051c4b8ba3fa163a0b08c428/pyfiglet-1.0.4.tar.gz"
    sha256 "db9c9940ed1bf3048deff534ed52ff2dafbbc2cd7610b17bb5eca1df6d4278ef"
  end

  resource "shapely" do
    url "https://files.pythonhosted.org/packages/f3/ab/924b6e202f796d270a3041a230151f7908db5ea48c74effe6f8023e9bd05/shapely-2.2.0.tar.gz"
    sha256 "e8865e553d874a1ec4a032057ea81fca9def37b188cd8fb550af3b3480b3f88c"
  end

  resource "tqdm" do
    url "https://files.pythonhosted.org/packages/68/5d/76f17d96e65e5f163a14e16be5e52e6b86aab549c9fd36a016e731256081/tqdm-4.70.2.tar.gz"
    sha256 "ade66c02b42aad5b97ae4ac56d6a3811e1bba404be081ae325e95d510f39079c"
  end

  allow_network_access! :build

  def install
    numpy_include = formula_opt_lib("numpy")/Language::Python.site_packages(python3)/"numpy/_core/include"
    geos_include = formula_opt_include("geos")
    geos_lib = formula_opt_lib("geos")

    ENV.prepend "CFLAGS", "-I#{numpy_include} -I#{geos_include}"
    ENV.prepend "LDFLAGS", "-L#{geos_lib}"

    virtualenv_install_with_resources
    generate_completions_from_executable(bin/"overturemaps", shell_parameter_format: :click)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/overturemaps --version")
    output = shell_output("#{bin}/overturemaps download 2>&1", 2)
    assert_match "Missing option", output
  end
end
