class MetaPackageManager < Formula
  include Language::Python::Virtualenv
  include Language::Python::Shebang

  desc "Wrapper around all package managers with a unifying CLI"
  homepage "https://kdeldycke.github.io/meta-package-manager/"
  url "https://files.pythonhosted.org/packages/d4/69/fefb9bb89dff71c3ee954d18ee684993a96118505ba1869ac2e48a17c989/meta_package_manager-8.4.0.tar.gz"
  sha256 "c05b35c00f49cf11ecd6f31b197793f14fd52ae74fd88d719d24db67850fad6f"
  license "GPL-2.0-or-later"
  head "https://github.com/kdeldycke/meta-package-manager.git", branch: "main"

  bottle do
    manifest_sha256 "0babc263a35795ef5c198ffefaf61a4a9decc55e86e261737606bf091cf8d804"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4d3a07021a6376fc25a92a1259d54afca5d9eed2f75d3478aa1646b0d48b507f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d3fbe1edbcf1f0d4ba04e44fd0da28ff56af47cc8f0990adbab144a334e684d9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "68d55d7a1c2eb4f3ca40f09d4f0f00e43e0a875c12145ff25c1d155444850031"
    sha256 cellar: :any,                 arm64_linux:       "33d5bb3b2b51d7c608ea84c3cd66c5c3c29a68ae51df7e3100b5db2a7592d88d"
    sha256 cellar: :any,                 x86_64_linux:      "6e0749d02f89b3636afb40d1c39d2f0c841b621a79520641f36684b87aefb3d7"
  end

  depends_on "rust" => :build

  depends_on "certifi" => :no_linkage
  depends_on "libyaml"
  depends_on "python@3.15"
  depends_on "rpds-py" => :no_linkage

  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  pypi_packages exclude_packages: ["certifi", "rpds-py"]

  resource "bracex" do
    url "https://files.pythonhosted.org/packages/e5/26/46723beea0b22496e0f7aa45652d931ee6fcbe4b50b48b9ce5a5eeb30914/bracex-3.4.tar.gz"
    sha256 "97b698bd66691da354db9b8886070376ca7d42b104de2b520c67d251eeffbff8"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "click-extra" do
    url "https://files.pythonhosted.org/packages/b5/30/e701a017fe0a04b69570839871893274cef3108724e8669de3996bb70c09/click_extra-10.5.0.tar.gz"
    sha256 "3e0350b871be65c103dad2bab7aa6b56a0cb7d252ff30861d714d8dcf6e7722e"
  end

  resource "cloup" do
    url "https://files.pythonhosted.org/packages/15/97/330a4dc3bb69cfee6a2934e74e67fc51c91edc730dc0d77f4d8f9cac7f5d/cloup-4.1.1.tar.gz"
    sha256 "2e498b1b0e6fcb9bada23ee321146d5388077ecd08eab0b4e63420accb4ea905"
  end

  resource "extra-platforms" do
    url "https://files.pythonhosted.org/packages/9d/b9/62e79fea96027c7a56adef1f3c590dbeb4e5ed80de987d50606389ad3e68/extra_platforms-15.1.0.tar.gz"
    sha256 "29487c0fa5e49f3204dbca7d365912abb3bd59a531bce95f64d79641380a79aa"
  end

  resource "tabulate" do
    url "https://files.pythonhosted.org/packages/46/58/8c37dea7bbf769b20d58e7ace7e5edfe65b849442b00ffcdd56be88697c6/tabulate-0.10.0.tar.gz"
    sha256 "e2cfde8f79420f6deeffdeda9aaec3b6bc5abce947655d17ac662b126e48a60d"
  end

  resource "tomli-w" do
    url "https://files.pythonhosted.org/packages/19/75/241269d1da26b624c0d5e110e8149093c759b7a286138f4efd61a60e75fe/tomli_w-1.2.0.tar.gz"
    sha256 "2dd14fac5a47c27be9cd4c976af5a12d87fb1f0b4512f81d69cce3b35ae25021"
  end

  resource "tomlrt" do
    url "https://files.pythonhosted.org/packages/c5/0b/f1b180ba04da2ccbbabbe22166ae7a53be194d2b73245f176de13e6950ee/tomlrt-2.3.7.tar.gz"
    sha256 "0a76807a9acfc2a2cd3a8f295140902c3d6491af48459648a65967be7dc5ac1e"
  end

  resource "wcmatch" do
    url "https://files.pythonhosted.org/packages/73/4d/175fe4afa45e3dbdfdb7fb261f46b8061233e11f0251c09a3d08f14a0cf2/wcmatch-13.0.2.tar.gz"
    sha256 "d11f6f1990fdd1e789228af4149ad7967ba9cd8a1c94a2aba9fa7d68afdb12c2"
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/26/a7/47de4acf6d05145685a9c8ac9de666af935a1cf491197e8add76d4c4f21d/wcwidth-0.9.6.tar.gz"
    sha256 "17ed780897b9dcc95eb71324425b2bc0500a6f4d4f2461db6ac4fd212daa3f3c"
  end

  allow_network_access! :build

  def install
    rewrite_shebang detected_python_shebang, "meta_package_manager/bar_plugin.py"
    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"mpm", shell_parameter_format: :click)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mpm --version")

    # Check mpm is detecting brew and report it as a manager in a table row.
    assert_match "brew,Homebrew Formulae,✓,✓",
      shell_output("#{bin}/mpm --table-format csv --all-managers managers")
    # Check mpm is reporting itself as installed via brew in a table row.
    assert_match "meta-package-manager,,brew,#{version}", shell_output("#{bin}/mpm --table-format csv installed")
  end
end
