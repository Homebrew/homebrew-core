class Overturemaps < Formula
  include Language::Python::Virtualenv

  desc "Python tools for interacting with Overture Maps data"
  homepage "https://overturemaps.org"
  url "https://files.pythonhosted.org/packages/c0/c4/8b6ad247e074dc7690123b176a025e8144e39ffcea7e72a6f3b194c98875/overturemaps-2.1.1.tar.gz"
  sha256 "c8cdaf330271e348f70666fe5fde14a9f152037b59713e1fc355ab49b4249d9a"
  license "MIT"
  revision 1
  head "https://github.com/OvertureMaps/overturemaps-py.git", branch: "main"

  bottle do
    manifest_sha256 "20311baf711d93fe4e1aa6a866cd31c7538d4d7746046cb01f465bbe79af36ca"
    sha256 cellar: :any, arm64_golden_gate: "f3143d40e11e8facee1238487bb436ca8d47925f6fdabe30974e2151369a1dd3"
    sha256 cellar: :any, arm64_tahoe:       "cf0f3e0cd7d574160403bbdfd0a488e189fb743807fa30a1bc72f4e2dc158b6c"
    sha256 cellar: :any, arm64_sequoia:     "c7c7f3bd43a892bfcb8cb8a7a971230313dc3bd03e3ed685c2cad8e3dddf8a9a"
    sha256 cellar: :any, arm64_linux:       "6f00f34f372cb65daca21bc16b63fefd1fff1d313bc7802db7be82499d361c21"
    sha256 cellar: :any, x86_64_linux:      "d4313f21827c0dff4a062ebe8121a2a32ae97f61cbd44a6b714591159f0f1855"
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

  pypi_packages exclude_packages: %w[numpy orjson],
                extra_packages:   "meteorjson"

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "colorama" do
    url "https://files.pythonhosted.org/packages/d8/53/6f443c9a4a8358a93a6792e2acffb9d9d5cb0a5cfd8802644b7b1c9a02e4/colorama-0.4.6.tar.gz"
    sha256 "08695f5cb7ed6e0531a20572697297273c47b8cae5a63ffc6d6ed5c201be6e44"
  end

  resource "meteorjson" do
    url "https://files.pythonhosted.org/packages/6b/5f/a1672c32245cba237bbd77c2fafbb07ca50fd5330c1268c694259ddbc947/meteorjson-3.13.0.tar.gz"
    sha256 "0e88f4df859e88580cda521e9c84a22260f35cddd94fe9be91b2938e6ba35cdd"
  end

  resource "pyarrow" do
    url "https://files.pythonhosted.org/packages/bc/5e/9cb2a56d5e293aab4e2fbecc5b0620d93227d66b8d5a63c554c31e1f80fe/pyarrow-26.0.1.tar.gz"
    sha256 "93affcbd8a343e98dc19e9ec8fe17271ebf8fe98102d8b7454175074409f8b72"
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
    url "https://files.pythonhosted.org/packages/0d/ea/b2a5bd54b28a324dae8211928b2d730b6547500342c7e6c6dea08bd0a485/tqdm-4.70.1.tar.gz"
    sha256 "cefd0eca11b2a37a3aee776544d4f4ae913f02688135b5556b8788dfa474afc4"
  end

  # orjson has unpatched critical vulnerabilities, so we use its fork meteorjson instead.
  # https://blog.trailofbits.com/2026/12/10/unpatched-critical-vulnerabilities-in-orjson/
  # TODO: This is only a stopgap measure. Check if upstream has mitigated this.
  patch do
    file "Patches/overturemaps/no-orjson.patch"
    type :unofficial
    resolves "CVE-2026-111182", "CVE-2026-111186", "CVE-2026-111189",
             "CVE-2026-120505", "CVE-2026-120506"
  end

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
