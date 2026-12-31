class Gersemi < Formula
  include Language::Python::Virtualenv

  desc "Formatter to make your CMake code the real treasure"
  homepage "https://github.com/BlankSpruce/gersemi"
  url "https://files.pythonhosted.org/packages/75/63/e82f9cfdb3c00f78b05cc8b0f3f12e36a2ec0f01e23d4fa0c42b2ec7a91f/gersemi-0.30.3.tar.gz"
  sha256 "46a08c9042bc330eba52bb2caa2696ea62e60df2f44afa503bfa04898e9ad94d"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "6a72b4671624b41a37fc4bffb5a0844a0073301dd264df73b6ef5a79455e8e3a"
    sha256 cellar: :any, arm64_golden_gate: "7ddd40b60e32996b787cd88c3008521d2194d513ea1982e6e909ed49558cdd33"
    sha256 cellar: :any, arm64_tahoe:       "088eb41dc8fe9dcb6f171812e85686824071e5b2550166becd474b1c09926295"
    sha256 cellar: :any, arm64_sequoia:     "7cb1bf343e8d9a737538c7d3b36f7d397445f0faa8e77d208314d550741f6f4a"
    sha256 cellar: :any, arm64_linux:       "b9ed7468f838ae4f41ad3160d81216029fa6e42dc765d406f2a4b9bf46ff5228"
    sha256 cellar: :any, x86_64_linux:      "d721d1673a51aa6dba914562c0d77dbd1919d1ff435de458d741929bf5c6c60b"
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
