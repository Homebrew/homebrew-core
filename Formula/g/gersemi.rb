class Gersemi < Formula
  include Language::Python::Virtualenv

  desc "Formatter to make your CMake code the real treasure"
  homepage "https://github.com/BlankSpruce/gersemi"
  url "https://files.pythonhosted.org/packages/9a/3e/ad6c3149119a30d4b219c8697fd2c237428c7669f6a69a0ed757fae14ad6/gersemi-0.30.1.tar.gz"
  sha256 "0f9b4b9e68048e94c1f349fdb0fcc7433026b8125a1ad227dacbe1c0fb9951d5"
  license "MPL-2.0"

  bottle do
    manifest_sha256 "85317acb95448a53da93edd2133446aa4d94c71fb453299784fe62ed922554a3"
    sha256 cellar: :any, arm64_golden_gate: "1c2f9194ec763d08207b7922e68449da879cb40995dabeada1a15fee72c7d485"
    sha256 cellar: :any, arm64_tahoe:       "6f6cb7b6d7c1af25dc8f771db74c424c57e4f49288eeb20e7d56ec4523fec41c"
    sha256 cellar: :any, arm64_sequoia:     "8451f387bb39ebf3513089cc35dab961d50f9a5e1450fc8a6a62117cf45035e1"
    sha256 cellar: :any, arm64_linux:       "c8973c5195515805e1b688d6c3dbb8519ddb6c3a072b73985a1d8783554b6b5a"
    sha256 cellar: :any, x86_64_linux:      "0be4141476dd547e5156703b12493dd84f82647ff35d7bf073bd09357d570124"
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
