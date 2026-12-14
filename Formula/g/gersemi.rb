class Gersemi < Formula
  include Language::Python::Virtualenv

  desc "Formatter to make your CMake code the real treasure"
  homepage "https://github.com/BlankSpruce/gersemi"
  url "https://files.pythonhosted.org/packages/53/28/0197d74d3a353171bf3b0bb1bf445f89109180266e07b34d49d2c5711a89/gersemi-0.30.0.tar.gz"
  sha256 "394524b29533061bb5e85ca568027a15565262c7b8512d6af7330d2d77f036c2"
  license "MPL-2.0"

  bottle do
    rebuild 1
    manifest_sha256 "8b4b258d5c169cdde91ed768ee69e0baa809acd6cb74f424dfd4a1328dc4da70"
    sha256 cellar: :any, arm64_golden_gate: "e2abbfdc83a8a95b02e9f874b6c23bbe7821703758408086176ebf9a414c5d60"
    sha256 cellar: :any, arm64_tahoe:       "a5b3b993074eaadd2d9f8298d2fb5d561b2fe3f99cf3ffa4c17278cbec080b02"
    sha256 cellar: :any, arm64_sequoia:     "fe4a48e58a4c5221bd390ca17f4be4df85a6b899e92eef51c516a89e82b9b1ad"
    sha256 cellar: :any, arm64_linux:       "3117b7c13ea6f3ada303ddfa0d21820398210b97b1fdf37ebc436a3762791463"
    sha256 cellar: :any, x86_64_linux:      "ebae32e9f45d3018bae350324b9fefdd0612a3c5124c94734978e55353689934"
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
