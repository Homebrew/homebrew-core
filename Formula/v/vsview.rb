class Vsview < Formula
  include Language::Python::Virtualenv

  desc "Next-generation VapourSynth previewer"
  homepage "https://jaded-encoding-thaumaturgy.github.io/vs-view/"
  url "https://files.pythonhosted.org/packages/31/74/7a40237d30643f3f730163f47134db9afdc6e829a41f42bdcada3b109711/vsview-0.18.0.tar.gz"
  sha256 "216c1f36c5f9d92d40ba9ab8203123f24c3dedd25ad0c713e4e2ba61b4854d95"
  license all_of: [
    "EUPL-1.2",
    all_of: ["MIT", "Apache-2.0", "ISC", "OFL-1.1"], # src/vsview/assets/
  ]

  bottle do
    manifest_sha256 "4db47b88a7de83cf6273fdad338138a512cce1210c5ec1def9242073876f3a29"
    sha256 cellar: :any, arm64_golden_gate: "9597954f9b60a6d0d1de6e1d0c249f84d0d6d2422e19c96661976432aaaa5a11"
    sha256 cellar: :any, arm64_tahoe:       "079c5e41cd87cd252e4b48eda0f68ff9e3d3d007c910d52e02da17c86c4d5832"
    sha256 cellar: :any, arm64_sequoia:     "6d6cee97bc8fd8187c8d658a6f75bfad1c6af0a6c1acc79cd2d18d89eab1d8e6"
    sha256 cellar: :any, arm64_linux:       "ae995caf77db02fc3b0bb3e5fdf2b2773bc1798fe98bb8fac67d8c27b4442a36"
    sha256 cellar: :any, x86_64_linux:      "3156dbc8fec589310d6875b1bf352cf1b2d13571b93203672263e722dac880fb"
  end

  depends_on "cmake" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "numpy"
  depends_on "pydantic" => :no_linkage
  depends_on "pyside"
  depends_on "python@3.15"
  depends_on "vapoursynth"
  depends_on "vapoursynth-bestsource" => :no_linkage
  depends_on "vapoursynth-vszip" => :no_linkage
  depends_on "zstd"

  on_linux do
    depends_on "patchelf" => :build
    depends_on "cryptography"
  end

  pypi_packages package_name:     "vsview[recommended]",
                exclude_packages: %w[cryptography numpy pyside6 pydantic vapoursynth
                                     vapoursynth-bestsource vapoursynth-akarin vapoursynth-vszip],
                extra_packages:   %w[jeepney secretstorage] # Linux-only

  resource "attrs" do
    url "https://files.pythonhosted.org/packages/9a/8e/82a0fe20a541c03148528be8cac2408564a6c9a0cc7e9171802bc1d26985/attrs-26.1.0.tar.gz"
    sha256 "d03ceb89cb322a8fd706d4fb91940737b6642aa36998fe130a9bc96c985eff32"
  end

  resource "charset-normalizer" do
    url "https://files.pythonhosted.org/packages/c2/c3/cae6d3bdefd96a941ffc247c714ac4babc488a69012e11c058f6c17c6c47/charset_normalizer-3.5.3.tar.gz"
    sha256 "a250888753faa289e2997962fbb17c4960cbdb58575533ca6fceee68c224bdff"
  end

  resource "cyclopts" do
    url "https://files.pythonhosted.org/packages/cb/e5/871daafe63bbb90fb8e89c17b37ed822082a7f80e17024ce44fe2060cc77/cyclopts-5.10.0.tar.gz"
    sha256 "616becab116d5796c3a75b87b325927e3901ad5a5fdb764a307056a13ec27b90"
  end

  resource "docstring-parser" do
    url "https://files.pythonhosted.org/packages/e0/4d/f332313098c1de1b2d2ff91cf2674415cc7cddab2ca1b01ae29774bd5fdf/docstring_parser-0.18.0.tar.gz"
    sha256 "292510982205c12b1248696f44959db3cdd1740237a968ea1e2e7a900eeb2015"
  end

  resource "h11" do
    url "https://files.pythonhosted.org/packages/01/ee/02a2c011bdab74c6fb3c75474d40b3052059d95df7e73351460c8588d963/h11-0.16.0.tar.gz"
    sha256 "4e35b956cf45792e4caa5885e69fba00bdbc6ffafbfa020300e549b208ee5ff1"
  end

  resource "jaraco-classes" do
    url "https://files.pythonhosted.org/packages/06/c0/ed4a27bc5571b99e3cff68f8a9fa5b56ff7df1c2251cc715a652ddd26402/jaraco.classes-3.4.0.tar.gz"
    sha256 "47a024b51d0239c0dd8c8540c6c7f484be3b8fcf0b2d85c13825780d3b3f3acd"
  end

  resource "jaraco-context" do
    url "https://files.pythonhosted.org/packages/af/50/4763cd07e722bb6285316d390a164bc7e479db9d90daa769f22578f698b4/jaraco_context-6.1.2.tar.gz"
    sha256 "f1a6c9d391e661cc5b8d39861ff077a7dc24dc23833ccee564b234b81c82dfe3"
  end

  resource "jaraco-functools" do
    url "https://files.pythonhosted.org/packages/6c/1f/c23395957d41ccf27c4e535c3d334c4051e5395b3752057ba4cbaec35c56/jaraco_functools-4.6.0.tar.gz"
    sha256 "880c577ec9720b3a052d5bc611fb9f2269b3d87902ef42440df443b88e443280"
  end

  resource "jeepney" do
    url "https://files.pythonhosted.org/packages/7b/6f/357efd7602486741aa73ffc0617fb310a29b588ed0fd69c2399acbb85b0c/jeepney-0.9.0.tar.gz"
    sha256 "cf0e9e845622b81e4a28df94c40345400256ec608d0e55bb8a3feaa9163f5732"
  end

  resource "jetpytools" do
    url "https://files.pythonhosted.org/packages/58/8e/a2bac7aff00b0016ba0ceba14cd407dc5755de92581f07bb13ec08a14d1b/jetpytools-3.3.2.tar.gz"
    sha256 "d15134ceb3fd5a6472d62f7afcd7425699ccdcff8cb63e6026ad95d9f98e67b5"
  end

  resource "jh2" do
    url "https://files.pythonhosted.org/packages/57/fa/a3ba1417800b142d6777c48657f6b01fc46bd1a4777aba979463e36d78c5/jh2-5.0.15.tar.gz"
    sha256 "53fb377caca50441fd1892f60745c44d3ba8c43844c3792e73c34bf9f841adaf"
  end

  resource "jinja2" do
    url "https://files.pythonhosted.org/packages/df/bf/f7da0350254c0ed7c72f3e33cef02e048281fec7ecec5f032d4aac52226b/jinja2-3.1.6.tar.gz"
    sha256 "0137fb05990d35f1275a587e9aee6d56da821fc83491a0fb838183be43f66d6d"
  end

  resource "keyring" do
    url "https://files.pythonhosted.org/packages/43/4b/674af6ef2f97d56f0ab5153bf0bfa28ccb6c3ed4d1babf4305449668807b/keyring-25.7.0.tar.gz"
    sha256 "fe01bd85eb3f8fb3dd0405defdeac9a5b4f6f0439edbb3149577f244a2e8245b"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "markupsafe" do
    url "https://files.pythonhosted.org/packages/38/9b/e422a865e1d5d57d0e509b4e0bf1c1a70a7f6382c29a5aa428df994c8bc8/markupsafe-3.0.4.tar.gz"
    sha256 "2e9ad7dd851bf45fab9f75cbff4cb493fee9979e8d8c7c9c3ee119022518edd6"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "more-itertools" do
    url "https://files.pythonhosted.org/packages/52/b8/c63995bebbb9ac9c059350e0fb8c82c2420c85aeca7d34e40aecf3df9281/more_itertools-11.2.1.tar.gz"
    sha256 "cbf08fd0af284dc69718b9b76a8e6203df624d70209ea511e4219d350c856f63"
  end

  resource "niquests" do
    url "https://files.pythonhosted.org/packages/ee/d9/89ee279207d8d10329fbbadaba9d3fb1dff560c57821dc631a1ad5a86573/niquests-3.21.6.tar.gz"
    sha256 "d7bc395f1c6e64d750fa806b073e0a5dcceddcf4075e8277e8d31b0d48eb7dd6"
  end

  resource "pathvalidate" do
    url "https://files.pythonhosted.org/packages/fa/2a/52a8da6fe965dea6192eb716b357558e103aea0a1e9a8352ad575a8406ca/pathvalidate-3.3.1.tar.gz"
    sha256 "b18c07212bfead624345bb8e1d6141cdcf15a39736994ea0b94035ad2b1ba177"
  end

  resource "platformdirs" do
    url "https://files.pythonhosted.org/packages/b8/8d/c3b0840a40572d99481fdec63432d5c628be59b9757f1c94252c6196a8b6/platformdirs-4.16.0.tar.gz"
    sha256 "95b650a05a7ff99a7b1dc618e19ae3fd4711431d0bd42fef3ece7d4014b6a2ef"
  end

  resource "pluggy" do
    url "https://files.pythonhosted.org/packages/bf/db/7fc19e6f2dc92a966727031389fc2e08b558f0f25eb7403c1119ad4713cd/pluggy-1.7.0.tar.gz"
    sha256 "d1eaa46ebb595891b860ab086b4d09c8588af65ebd4361b8e8f4bb8920b90ba8"
  end

  resource "psutil" do
    url "https://files.pythonhosted.org/packages/aa/c6/d1ddf4abb55e93cebc4f2ed8b5d6dbad109ecb8d63748dd2b20ab5e57ebe/psutil-7.2.2.tar.gz"
    sha256 "0746f5f8d406af344fd547f1c8daa5f5c33dbc293bb8d6a16d80b4bb88f59372"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "qh3" do
    url "https://files.pythonhosted.org/packages/0a/bd/9ab6755713ab12e8aa63dfc84a7da66ce7baf55a6ca9f14ae39c852afcfb/qh3-2.1.2.tar.gz"
    sha256 "ccf0b12a86420215efd756992e210cd0b1f76db64511a5071cdbb1d00f8284d8"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "rich-rst" do
    url "https://files.pythonhosted.org/packages/cf/0e/faf7c7e36630561e3e9611730c47510cd972dd5fde8f95941ff78f76accd/rich_rst-2.2.0.tar.gz"
    sha256 "b1e6a67f8f694a6f36035624bf73e2b1a0a4be13edaf3ba5e654d9758b61073a"
  end

  resource "secretstorage" do
    url "https://files.pythonhosted.org/packages/1c/03/e834bcd866f2f8a49a85eaff47340affa3bfa391ee9912a952a1faa68c7b/secretstorage-3.5.0.tar.gz"
    sha256 "f04b8e4689cbce351744d5537bf6b1329c6fc68f91fa666f60a380edddcd11be"
  end

  resource "urllib3-future" do
    url "https://files.pythonhosted.org/packages/ad/d6/bf2a5f97416e65ed281eb0ddf96d3a7b4c8931a44b889e8f412e038f3262/urllib3_future-2.26.900.tar.gz"
    sha256 "da9bec94835f11fcbd7cae2182025313a66dacf06c6dc242b9489419388e36a1"
  end

  resource "vapoursynth-fftspectrum-rs" do
    url "https://files.pythonhosted.org/packages/13/56/9771adfbc1195017e887142cf03253316efac3d21d2f7f10900bdcf628df/vapoursynth_fftspectrum_rs-1.0.13.tar.gz"
    sha256 "bd2347222d833d82ba8f3b4e4cf45aea6276b7c48e5c3eb510198520bf15ebe6"
  end

  resource "vsjetengine" do
    url "https://files.pythonhosted.org/packages/43/b9/9f68af74862852b5b32259a034ebefff9f82cc056121b1adfc85665a2e8f/vsjetengine-2.2.1.tar.gz"
    sha256 "717b3d304b58849a3fcd3dd1aa4a17bc6d503046ea8cd85c1bc21297b3b5aabd"
  end

  resource "vsjetpack" do
    url "https://files.pythonhosted.org/packages/21/62/2b26cba9fbfc0a5075ed9b5f4a1c96e7dff8e5951e3c366f5f4f0923b63d/vsjetpack-3.0.0.tar.gz"
    sha256 "7b06c85c39ba1b13d2cfdb74d4190dfdeb2c3d74f4034ab3a6636414f6951aa9"
  end

  resource "vspackrgb" do
    url "https://files.pythonhosted.org/packages/8c/31/b86c8da20ec38f49ef1ff57cb44785526e80fb2fd616d0ef3561b95e2fac/vspackrgb-2.0.0.tar.gz"
    sha256 "2325f436c00f943d182c233d73a3a529e050a3b03ff5144d56ac1f22e29f31d1"
  end

  resource "vsview-comp" do
    url "https://files.pythonhosted.org/packages/5f/32/7974db9b0e891ee367bd8cdb6a2e21cbd79b7a6f923fcb738e6f2cfe10db/vsview_comp-0.18.0.tar.gz"
    sha256 "2bda7e94a436601ebf01696dc64cd6d18c6d495b540e7581135e3a7723a8c462"
  end

  resource "vsview-fftspectrum" do
    url "https://files.pythonhosted.org/packages/d3/d8/7219cc9556278022a583963d5e260c5f3285398804f181fda6ef5c06b03d/vsview_fftspectrum-0.5.0.tar.gz"
    sha256 "4db20abfc1e9c3c047c4d0c228f53035caab0603b4e588591b7b51f0bb037d00"
  end

  resource "vsview-frameprops-extended" do
    url "https://files.pythonhosted.org/packages/fc/70/dfafc47ef8c5eb89e5de963f087e91149bf77d093156b1a12aecc7d6e800/vsview_frameprops_extended-0.4.0.tar.gz"
    sha256 "fd2750495b8861b6b0cce15a73ae55510f0a18803bbb67b0cd36cbbaa7e97aa2"
  end

  resource "vsview-split-planes" do
    url "https://files.pythonhosted.org/packages/b3/61/b6af1b8d2f234f1cb376a46120febe2aec8ab4d9baa036656e98df0c6f59/vsview_split_planes-0.5.0.tar.gz"
    sha256 "46c6162fe7cc885d05aa46fe6aaac2a1b98502862f8ffe00f309c49beff8dfb6"
  end

  resource "wassima" do
    url "https://files.pythonhosted.org/packages/5c/8e/9167e3e39e921833d35119849422cfbbba68c90ad0723c2a9c7965303195/wassima-2.1.5.tar.gz"
    sha256 "b02c1985e527c9539396cc85b909857d810dafaaa318a30266e585a0e7135f54"
  end

  allow_network_access! :build

  def install
    # Work around superenv breaking aws-lc-sys `-O0` needed to build CPU Jitter RNG
    ENV["AWS_LC_SYS_NO_JITTER_ENTROPY"] = "1"
    # Stop urllib3-future shipping a `.pth` that overrides urllib3 and breaks nested builds
    ENV["URLLIB3_NO_OVERRIDE"] = "1"

    without = %w[jeepney secretstorage] unless OS.linux?
    virtualenv_install_with_resources(without:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vsview version 2>&1")
    return if OS.mac? # unable to run vsview in macOS sandbox

    ENV["COLUMNS"] = "120"
    ENV["QT_QPA_PLATFORM"] = "minimal"
    output_log = testpath/"output.log"
    pid = spawn bin/"vsview", "--no-settings", "--verbose", [:out, :err] => output_log.to_s
    begin
      sleep 10
      assert_match "Plugin integration, finalized", output_log.read
    ensure
      Process.kill "TERM", pid
      Process.wait pid
    end
  end
end
