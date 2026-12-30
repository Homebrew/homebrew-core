class Gersemi < Formula
  include Language::Python::Virtualenv

  desc "Formatter to make your CMake code the real treasure"
  homepage "https://github.com/BlankSpruce/gersemi"
  url "https://files.pythonhosted.org/packages/53/a9/da700bc5f9c3fe01c7d10f259642295f79bf208f35fd66f068c30fe38abf/gersemi-0.30.2.tar.gz"
  sha256 "37a58f677e2dbade11fb8a3bea9c78f30e930b28db03ff93702caed2ded3cb21"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "efecb6fd94246889e20c61b80859075f3a8a469b6ff660704e2fa4ebec74bec8"
    sha256 cellar: :any, arm64_golden_gate: "08555c18d41d7bfab0143ea6a76aa0b7865acd3ba7609503eed1ae46c85150e5"
    sha256 cellar: :any, arm64_tahoe:       "565330815289116f839ffd67bb231edba3fdf552de18ff78b77095b770494694"
    sha256 cellar: :any, arm64_sequoia:     "23dd673a5f73c27a5d070fa78852d7c64a826e651aa1811743c3c4b75658bde8"
    sha256 cellar: :any, arm64_linux:       "dc4e8157314b2a5fda495c3c1e16332527a589391dacd6f2511a2a10774589a6"
    sha256 cellar: :any, x86_64_linux:      "0149f2d33f8a56a46d937c1566979358baae5a05eaae36c72ffcc0fc32ebe8c6"
  end

  depends_on "rust" => :build
  depends_on "libyaml"
  depends_on "python@3.15"

  resource "pyyaml" do
    url "https://files.pythonhosted.org/packages/e8/84/61687654a726c5a28b92f74c70745ee9bf769167e0222135399fe183abbe/pyyaml-6.0.5.tar.gz"
    sha256 "0a4ff1cc504d5eb9d6b29df2b701379809d9a98a6d30c09a0ae135feb9b3b5f4"
  end

  allow_network_access! :build

  def install
    ENV["CARGO_VERSION"] = Formula["rust"].version.to_s
    virtualenv_install_with_resources
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/gersemi --version")

    (testpath/"CMakeLists.txt").write <<~CMAKE
      cmake_minimum_required(VERSION 3.10)
      project(TestProject)

      add_executable(test main.cpp)
    CMAKE

    # Return 0 when there's nothing to reformat.
    # Return 1 when some files would be reformatted.
    system bin/"gersemi", "--check", testpath/"CMakeLists.txt"

    system bin/"gersemi", testpath/"CMakeLists.txt"

    expected_content = <<~CMAKE
      cmake_minimum_required(VERSION 3.10)
      project(TestProject)

      add_executable(test main.cpp)
    CMAKE

    assert_equal expected_content, (testpath/"CMakeLists.txt").read
  end
end
