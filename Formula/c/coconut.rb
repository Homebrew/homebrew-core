class Coconut < Formula
  include Language::Python::Virtualenv

  desc "Simple, elegant, Pythonic functional programming"
  # https://coconut-lang.org/ is not reachable
  # TODO: report to the upstream
  homepage "https://github.com/evhub/coconut"
  url "https://files.pythonhosted.org/packages/e5/7e/caa41d9861ff5dcdcc9aa1c46f8aad8caa888f74badf0c1ca364771fdf45/coconut-3.4.0.tar.gz"
  sha256 "f7d92a0f832b664c8cde46ad92e84aa378989b5105cbdbcf8fb6a45f98e14c39"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "9b8f5360045102b18a5f5324cd3e2fd0ce5674c71aac8c4ab29fa3915882eed7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c3cf2680871d7a5b1b63c4379f974a13814b306d9a8d99d3079caf70d5a76349"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b2cab41493e6ceb2230ccf6aff13b083cf002a39949509fb05024a970dc166a6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0b788c5c51cff33e7f23445df2d3d995d30855445a5e1fcff031cfa8306c05e4"
    sha256 cellar: :any,                 arm64_linux:       "ac2410cf31e83dbc85f27c642fb837ad330023884c74df82ff63f85b9770a620"
    sha256 cellar: :any,                 x86_64_linux:      "43818f403eeec37c28fbf1e9259cc812a31f73a29b2e12499ea8548da92dd40c"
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
    url "https://files.pythonhosted.org/packages/e1/12/8954826475b900101a43ad3413a53b2669ccd76c3a524d2b84e0709de0c4/cpyparsing-2.4.7.2.5.2.tar.gz"
    sha256 "ad0628b7a0727afab832a94dd9cdbe0861740dc3feb8dafc65ad12242dff4427"
  end

  resource "idna" do
    url "https://files.pythonhosted.org/packages/f4/93/83426e4c44739bb1a111a50d9bbb4a6153da9626b0a662a5abf646d95a02/idna-3.22.tar.gz"
    sha256 "136575f565152762663bf6bd8c7f11b78fc2e31c9b7bc2305c5a7bc61b7788ed"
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
    url "https://files.pythonhosted.org/packages/26/a7/47de4acf6d05145685a9c8ac9de666af935a1cf491197e8add76d4c4f21d/wcwidth-0.9.6.tar.gz"
    sha256 "17ed780897b9dcc95eb71324425b2bc0500a6f4d4f2461db6ac4fd212daa3f3c"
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
