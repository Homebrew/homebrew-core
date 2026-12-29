class Gersemi < Formula
  include Language::Python::Virtualenv

  desc "Formatter to make your CMake code the real treasure"
  homepage "https://github.com/BlankSpruce/gersemi"
  url "https://files.pythonhosted.org/packages/9a/3e/ad6c3149119a30d4b219c8697fd2c237428c7669f6a69a0ed757fae14ad6/gersemi-0.30.1.tar.gz"
  sha256 "0f9b4b9e68048e94c1f349fdb0fcc7433026b8125a1ad227dacbe1c0fb9951d5"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "78c3b193bcb923848db3be62fcd0ef0dd5b665552df0fac2994e7b03d38bd16c"
    sha256 cellar: :any, arm64_golden_gate: "19400303f5556dff99a9bb95018d95e7773a4eaed9e8b4704ae182950e827f47"
    sha256 cellar: :any, arm64_tahoe:       "076550190cc7af6e15082f1618d93d5d7701dacd295f4c054cc0c2793e7b8aa2"
    sha256 cellar: :any, arm64_sequoia:     "fbc64c92fdaae31f41de6d6c742103b63c53ab20d4395a7f6b8ffbb839138fc8"
    sha256 cellar: :any, arm64_linux:       "83fd2ade77af60647bb3ae04d3dd4c632c9db0985d0b4ab9748fe6f13b92539c"
    sha256 cellar: :any, x86_64_linux:      "04b4c34dbd1bba327cc9020d201458b37fac0ab815958e2279de78fa3307fa69"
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
