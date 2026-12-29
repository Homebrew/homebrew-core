class BumpMyVersion < Formula
  include Language::Python::Virtualenv

  desc "Version bump your Python project"
  homepage "https://callowayproject.github.io/bump-my-version/"
  url "https://files.pythonhosted.org/packages/63/d4/3c6fe6d2a1b1b237226d99cad9ad71b844719e52092a42be2065807134be/bump_my_version-1.9.1.tar.gz"
  sha256 "4e3f7bf6a5f740ea60a94307dd784f5197e4cc30c125ce5d92616d6dab1f0cc3"
  license "MIT"
  head "https://github.com/callowayproject/bump-my-version.git", branch: "master"

  bottle do
    manifest_sha256 "7edfa06328fde8d060103fba5c31d0efd7a9fe7c4d7b04e0de26051b12ee20a2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "943c110f49da483102985ebf35a0391bedc161bdf52a9ab713e2a158915a6cf5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f41a6e64d078979249c4337e8d20f3f23731a880643423b66d38add9a4abf2ef"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2860d67be673ab4931e9eb7f0b280190957466b780bc58aa234704bf19497287"
    sha256 cellar: :any,                 arm64_linux:       "40ec2aed5b37fdc9509eb05b75e9723c351d99409d4c9ecb322343a46e01ba0a"
    sha256 cellar: :any,                 x86_64_linux:      "ecad98fb28952249bb7396ccff78f0586f325984c118c6b61893ed4c2ee9161e"
  end

  depends_on "certifi" => :no_linkage
  depends_on "pydantic" => :no_linkage
  depends_on "python@3.15"

  pypi_packages exclude_packages: ["certifi", "pydantic"]

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "bracex" do
    url "https://files.pythonhosted.org/packages/e5/26/46723beea0b22496e0f7aa45652d931ee6fcbe4b50b48b9ce5a5eeb30914/bracex-3.4.tar.gz"
    sha256 "97b698bd66691da354db9b8886070376ca7d42b104de2b520c67d251eeffbff8"
  end

  resource "click" do
    url "https://files.pythonhosted.org/packages/45/37/edbf1b0707709013c0cf2e8317e03d97ed29bf4cac709fe328904ae92a38/click-8.5.1.tar.gz"
    sha256 "9bbfada76703fd1d784b83eea012e3e8c6a001a876543ef104fa56aaaeb072b4"
  end

  resource "h11" do
    url "https://files.pythonhosted.org/packages/01/ee/02a2c011bdab74c6fb3c75474d40b3052059d95df7e73351460c8588d963/h11-0.16.0.tar.gz"
    sha256 "4e35b956cf45792e4caa5885e69fba00bdbc6ffafbfa020300e549b208ee5ff1"
  end

  resource "httpcore2" do
    url "https://files.pythonhosted.org/packages/b0/7d/326e14a6cefea596280dabd176cdd5c3dc81eb26e5df68105b74c6015661/httpcore2-2.18.2.tar.gz"
    sha256 "a794e9d7aecebfa87b67cb0d1b4db07eb307ffb7775c6c95c7f9de2e7b1c791d"
  end

  resource "httpx2" do
    url "https://files.pythonhosted.org/packages/87/14/df83a1a4c537d28c33ad5aaa023e3bfb8d30ba362b11786c13e3424dcf82/httpx2-2.18.2.tar.gz"
    sha256 "2efbda213d2f2d3dc92516b7269b18f038fde2abdaaec9a57f14fa169fee22db"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/d6/42/7307c420a8571c10f5a10ecc9f5cccbb433093f4ba69e03f32efb09e05e6/markdown_it_py-4.4.0.tar.gz"
    sha256 "fd3818d620986c906b06e15cd8d2013a55fe58c948ce1fe6f2ebf926145a0503"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "prompt-toolkit" do
    url "https://files.pythonhosted.org/packages/7d/ea/39b988c938f75cb75d7045b5c69f8bfed47ee2152c8837fb403de29d6fb8/prompt_toolkit-3.0.53.tar.gz"
    sha256 "9ec8a0ad96d5c56148b3f914aa79c1564c3fde5d2e6b876e7bc327e353cf8fa6"
  end

  resource "pydantic-settings" do
    url "https://files.pythonhosted.org/packages/5b/4f/bc9ffaa137ad0f0b0391632531e089cb0a6cfc879d7ef3185cfc00af60ab/pydantic_settings-2.16.4.tar.gz"
    sha256 "673acf91cd87e608bdebb9fe45796ba643714357299f9484642d5601b145b508"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/79/ed/5d12f19e8ad5e6a2ba0e1e10cdb1de6ee77a266065dc893645412aeb82bc/pygments-2.21.1.tar.gz"
    sha256 "53c6f74de0141a082ac434e208b3f467b4698804b75b40e5e1570f331b04243d"
  end

  resource "python-dotenv" do
    url "https://files.pythonhosted.org/packages/82/6c/4ad2b1fd498588b670e69dede1e18e9e12674789105b7bf0e373abbd06f2/python_dotenv-1.2.5.tar.gz"
    sha256 "1167a9181eac99aaee333b23145ef2c9c4f616bb079738aa7f4ccd2bbcaac245"
  end

  resource "questionary" do
    url "https://files.pythonhosted.org/packages/f6/45/eafb0bba0f9988f6a2520f9ca2df2c82ddfa8d67c95d6625452e97b204a5/questionary-2.1.1.tar.gz"
    sha256 "3d7e980292bb0107abaa79c68dd3eee3c561b83a0f89ae482860b181c8bd412d"
  end

  resource "rich" do
    url "https://files.pythonhosted.org/packages/c0/8f/0722ca900cc807c13a6a0c696dacf35430f72e0ec571c4275d2371fca3e9/rich-15.0.0.tar.gz"
    sha256 "edd07a4824c6b40189fb7ac9bc4c52536e9780fbbfbddf6f1e2502c31b068c36"
  end

  resource "rich-click" do
    url "https://files.pythonhosted.org/packages/96/3e/5688fdd83aea416de336582a274f2bc8236b5c261b04c11e17bc262786ad/rich_click-1.9.9.tar.gz"
    sha256 "324cba7513cd4187ee92b2eef21f071714e45be062458c8b157bd7e0c81103e3"
  end

  resource "tomlkit" do
    url "https://files.pythonhosted.org/packages/c9/85/4a7c68111c057a6498f5bc721ef93b388b420bb31d7020759f18a5f0c2ec/tomlkit-0.15.3.tar.gz"
    sha256 "b3c3020ec1a4bd469d12e31fb4da938e7f6ba758cdbec3fd9047db63120eaf81"
  end

  resource "truststore" do
    url "https://files.pythonhosted.org/packages/ee/9f/c5201d42a484c061e528825fc8e2d565f5abd50a4ced6fb7d29c4ec99b2b/truststore-0.10.5.tar.gz"
    sha256 "30d36967ccaded5cbb38d602c433f53600036c79d502f4533a49b60a03bbefcd"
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
    virtualenv_install_with_resources

    generate_completions_from_executable(bin/"bump-my-version", shell_parameter_format: :click)
  end

  test do
    ENV["COLUMNS"] = "80"
    assert_equal "bump-my-version, version #{version}", shell_output("#{bin}/bump-my-version --version").chomp

    (version_file = testpath/"VERSION").write "0.0.0"
    system bin/"bump-my-version", "bump", "--current-version", "0.0.0", "minor", version_file
    assert_match "0.1.0", version_file.read

    system bin/"bump-my-version", "bump", "--current-version", "0.1.0", "patch", version_file
    assert_match "0.1.1", version_file.read

    system bin/"bump-my-version", "bump", "--current-version", "0.1.1", "major", version_file
    assert_match "1.0.0", version_file.read
  end
end
