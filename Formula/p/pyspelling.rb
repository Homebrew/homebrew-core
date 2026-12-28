class Pyspelling < Formula
  include Language::Python::Virtualenv

  desc "Spell checker automation tool"
  homepage "https://facelessuser.github.io/pyspelling/"
  url "https://files.pythonhosted.org/packages/78/ab/32f62c30b792241842379016d911b6504730d04a4450610afac238d97ffe/pyspelling-2.14.1.tar.gz"
  sha256 "d55034983a89148b78cf0cdfbee9df2b70ad21336b41533d185f6c1c471ea7a0"
  license "MIT"

  bottle do
    manifest_sha256 "216c002a0371d066da2d3c97a9ffc9c1ec34d5c27c24d2634e03ea24a1dd3e98"
    sha256 cellar: :any, arm64_golden_gate: "5e824f70a4462d6c6e501f3fc9040c6f59ed7707101585136bbf06b4da1ad93c"
    sha256 cellar: :any, arm64_tahoe:       "43e4ca96a63e5fdb8369c3c8958f457b86412de4f97ffe262bc815553d396394"
    sha256 cellar: :any, arm64_sequoia:     "88b73f8bd0e3e02567829a2b66e59ec05b7ace0edad0514f911ccd37e15a818a"
    sha256 cellar: :any, arm64_linux:       "6713a2da7a0af8e39e29a7ad6e807155d0a48c12ba3695f7873d175835d28c96"
    sha256 cellar: :any, x86_64_linux:      "97aa4998c7ef45315e49c4ffd1ea2c77d53ede90d45ff73e7dcfc4f13400ddce"
  end

  depends_on "aspell" => :test
  depends_on "libyaml"
  depends_on "python@3.15"

  uses_from_macos "libxml2"
  uses_from_macos "libxslt"

  resource "beautifulsoup4" do
    url "https://files.pythonhosted.org/packages/43/65/318323f98dbee45d42dff61d8f047181bc6f2268a9068cfad035a46be5af/beautifulsoup4-4.15.0.tar.gz"
    sha256 "288e3ca7d54b06f2ac191970bc275c1939cb46d450b255bf6718b04aa37ab4f7"
  end

  resource "bracex" do
    url "https://files.pythonhosted.org/packages/4d/a3/ef68069f2405c9996322f5d990a52f7ee9aab6bdfe443888ffbbb0436e2d/bracex-3.3.tar.gz"
    sha256 "dbe5c3755b873c847a34ab1dd895069ec9b9556d918846a690b78d102afa9ed9"
  end

  resource "html5lib" do
    url "https://files.pythonhosted.org/packages/ac/b6/b55c3f49042f1df3dcd422b7f224f939892ee94f22abcf503a9b7339eaf2/html5lib-1.1.tar.gz"
    sha256 "b2e5b40261e20f354d198eae92afc10d750afb487ed5e50f9c4eaf07c184146f"

    # Fix to build with Python 3.14
    patch do
      url "https://github.com/html5lib/html5lib-python/commit/b90dafff1bf342d34d539098013d0b9f318c7641.patch?full_index=1"
      sha256 "779f8bab52308792b7ac2f01c3cd61335587640f98812c88cb074dce9fe8162d"
      type :unofficial
      resolves "https://github.com/html5lib/html5lib-python/pull/589"
    end
  end

  resource "lxml" do
    url "https://files.pythonhosted.org/packages/7c/b6/bf9f4746ced527642368ca56a9afe7f8c640fbf672c0f3d64d90f3d4a11f/lxml-6.2.1.tar.gz"
    sha256 "6cb01e7459e7a99d0e446ef323ec4e2c50549407d606756d1ed5f3e0dc82b8c6"
  end

  resource "markdown" do
    url "https://files.pythonhosted.org/packages/1c/ff/8644daa33bfdf552c9cfec8d1fc2c690f57a347808f62c406ac6557329c2/markdown-3.11.4.tar.gz"
    sha256 "c911a757f33d64a2578bed2d20c57e007b2aedd8a67bceabd593b31143d54ead"
  end

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  resource "six" do
    url "https://files.pythonhosted.org/packages/94/e7/b2c673351809dca68a0e064b6af791aa332cf192da575fd474ed7d6f16a2/six-1.17.0.tar.gz"
    sha256 "ff70335d468e7eb6ec65b95b99d3a2836546063f63acc5171de367e834932a81"
  end

  resource "soupsieve" do
    url "https://files.pythonhosted.org/packages/6a/1a/6be7f2948e3451db491bda7a8aaa4838d93c41953a3bc450ddba343b2038/soupsieve-4.1.5.tar.gz"
    sha256 "ecf116ecab8a6e45683751760e7b0808a830695ee0323ccb297bb25cb2f40646"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "wcmatch" do
    url "https://files.pythonhosted.org/packages/49/3f/a6dd21e32032b6b73a00cf08b52ddfe391c51bd65d63175944a5281b5944/wcmatch-13.0.1.tar.gz"
    sha256 "66f772f5cc9d493c0444bd347cfae85dc4254742a45823d65e29f9c1ee201cf7"
  end

  resource "webencodings" do
    url "https://files.pythonhosted.org/packages/d5/a0/8fd707bcb776a7be556bad06a2ea5fb9bd519df78ef8e26f70ccf0f38bff/webencodings-0.6.1.tar.gz"
    sha256 "565f9ad031c702dae404e27a099e3e09186a3ab1b9520f06d215502b651fd910"
  end

  allow_network_access! :build

  def install
    # Workaround for https://github.com/html5lib/html5lib-python/issues/593
    odie "Check if setuptools workaround can be removed!" if resource("html5lib").version > "1.1.0"
    (buildpath/"build-constraints.txt").write "setuptools<82\n"
    ENV["PIP_BUILD_CONSTRAINT"] = buildpath/"build-constraints.txt"

    virtualenv_install_with_resources
  end

  test do
    (testpath / "text.txt").write("Homebrew is my favourite package manager!")
    (testpath / "en-custom.txt").write("homebrew")
    (testpath / ".pyspelling.yml").write <<~YAML
      spellchecker: aspell
      matrix:
      - name: Python Source
        aspell:
          lang: en
          d: en_US
        dictionary:
          wordlists:
          - #{testpath}/en-custom.txt
        sources:
        - text.txt
    YAML

    output = shell_output(bin/"pyspelling", 1)
    assert_match <<~EOS, output
      Misspelled words:
      <text> text.txt
      --------------------------------------------------------------------------------
      favourite
      --------------------------------------------------------------------------------
    EOS
  end
end
