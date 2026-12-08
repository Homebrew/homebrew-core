class Coconut < Formula
  include Language::Python::Virtualenv

  desc "Simple, elegant, Pythonic functional programming"
  # https://coconut-lang.org/ is not reachable
  # TODO: report to the upstream
  homepage "https://github.com/evhub/coconut"
  url "https://files.pythonhosted.org/packages/6b/57/2177267c8d1831b110b513bf0309dd0904e452ef4bcb867c12d21004078c/coconut-3.3.1.tar.gz"
  sha256 "13957977ca66dc669fa852a588aa7a28e68fa64470f47d59e456f512939e57dd"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "453a5d7ad5deffe347af3831d488db96abe563968acf9a7177670d1b9d7994c7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "85cf6500c318bedf445d561bd63231295fe457163b52b72bb7cd6a6e5f302a4f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0156bda94af78dc1d3dd4da72867bd06b040c25661366141e5b8bbc1cc34a2b7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "93852f619e794a8e08b4ca6c66b6d736302356a2c6dfdcd5bd50fe8d81c1b908"
    sha256 cellar: :any,                 arm64_linux:       "124e787c9db37fea5e93eb57d7742c40f5cd0e00b68235b0b8ba88daa697710b"
    sha256 cellar: :any,                 x86_64_linux:      "c9bedace3dcd4e8831724b1c25a297d29d6b05af9b85f20db2d34fa35393107e"
  end

  depends_on "python@3.15"

  resource "anyio" do
    url "https://files.pythonhosted.org/packages/a1/98/7e457a3b014976887a050561955c0b76e1e7e2d6e27b78ecef2ef80518f2/anyio-4.16.0.tar.gz"
    sha256 "59bb03251907983d1603d27c3087ddb1e93299ea2163adcdba37899a4fb12ffb"
  end

  resource "async-generator" do
    url "https://files.pythonhosted.org/packages/ce/b6/6fa6b3b598a03cba5e80f829e0dadbb49d7645f523d209b2fb7ea0bbb02a/async_generator-1.10.tar.gz"
    sha256 "6ebb3d106c12920aaae42ccb6f787ef5eefdcdd166ea3d628fa8476abe712144"
  end

  resource "cpyparsing" do
    url "https://files.pythonhosted.org/packages/15/15/4f0a5ddce57656b21fbd3b4423ee83df22cf07499623cdee97ce56f3ff9d/cpyparsing-2.4.7.2.4.4.tar.gz"
    sha256 "3729ae7ad7e36338353638cd947580b25010f7646ca8b8e8d5f5c565771e4ac7"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f5/08/8eea9d4b8302028f3abb2c0813953f7aec26d33b7a8960ed760e65ff29fa/idna-3.20.tar.gz"
    sha256 "a7db850025b95ded1eae8a46181a1a6c56c92c96f0e2b005d9ff8dc0210cab44"
  end

  resource "prompt-toolkit" do
    url "https://files.pythonhosted.org/packages/7d/ea/39b988c938f75cb75d7045b5c69f8bfed47ee2152c8837fb403de29d6fb8/prompt_toolkit-3.0.53.tar.gz"
    sha256 "9ec8a0ad96d5c56148b3f914aa79c1564c3fde5d2e6b876e7bc327e353cf8fa6"
  end

  resource "psutil" do
    url "https://files.pythonhosted.org/packages/aa/c6/d1ddf4abb55e93cebc4f2ed8b5d6dbad109ecb8d63748dd2b20ab5e57ebe/psutil-7.2.2.tar.gz"
    sha256 "0746f5f8d406af344fd547f1c8daa5f5c33dbc293bb8d6a16d80b4bb88f59372"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  resource "setuptools" do
    url "https://files.pythonhosted.org/packages/70/b3/c19426f783614d625699a4b247faf628ea9ab1db228674491767b417f9e1/setuptools-84.2.1.tar.gz"
    sha256 "3ff8b3b5492a0aa66960f4419365a86b84e013070d4313e4d4a6894f5d64d6bc"
  end

  resource "tstr" do
    url "https://files.pythonhosted.org/packages/66/40/88e526174c65fe84552c5b920b0b7ec0787c52148106932cb72020561080/tstr-0.4.1.tar.gz"
    sha256 "bad326e07fe239eb4c63635964a6de9d55ff40ab223b04c6361b01c3b709523d"
  end

  resource "typing-extensions" do
    url "https://files.pythonhosted.org/packages/f6/cc/6253133b5bb138fc3306cebfbda2c520f545d36b5be2c7255cc528bb45d6/typing_extensions-4.16.0.tar.gz"
    sha256 "dc983d19a509c94dba722ee6abd33940f7c05a89e243c47e907eb4db6f1a43e5"
  end

  resource "wcwidth" do
    url "https://files.pythonhosted.org/packages/8e/da/d59374b2c893ae70a41fdb064637ccef218f25df8c67e5431a96708235d9/wcwidth-0.9.5.tar.gz"
    sha256 "713534e2ecb16e0fc39f19e0a5dda997da76d010953e9e8f803e7971f8accd80"
  end

  allow_network_access! :build

  def install
    virtualenv_install_with_resources
  end

  test do
    (testpath/"hello.coco").write <<~EOS
      "hello, world!" |> print
    EOS
    assert_match "hello, world!", shell_output("#{bin}/coconut -r hello.coco")
  end
end
