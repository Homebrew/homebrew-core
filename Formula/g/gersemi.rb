class Gersemi < Formula
  include Language::Python::Virtualenv

  desc "Formatter to make your CMake code the real treasure"
  homepage "https://github.com/BlankSpruce/gersemi"
  url "https://files.pythonhosted.org/packages/53/28/0197d74d3a353171bf3b0bb1bf445f89109180266e07b34d49d2c5711a89/gersemi-0.30.0.tar.gz"
  sha256 "394524b29533061bb5e85ca568027a15565262c7b8512d6af7330d2d77f036c2"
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
    url "https://files.pythonhosted.org/packages/76/b8/c0b780928e2fb1c87e9e375818c6f121da2398b071012d1747be300b83f4/pyyaml-6.0.4.tar.gz"
    sha256 "e24bf71af8a432d7808fabff134d38dfe16d3cbb41f2873bb4b1e42422de0a1a"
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
