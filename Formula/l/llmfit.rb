class Llmfit < Formula
  desc "Find what models run on your hardware"
  homepage "https://github.com/AlexsJones/llmfit"
  url "https://static.crates.io/crates/llmfit/llmfit-1.1.27.crate"
  sha256 "fe91149fbd8e4dfcd62cb8bdac060e4f6ac6056875de79bde72160883d55db21"
  license "MIT"
  head "https://github.com/AlexsJones/llmfit.git", branch: "main"

  bottle do
    manifest_sha256 "58d30075ed901412112042c06a8e39763823645331245c20e9df1dc90c818304"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "dbe339c8baefe3ba5b7b4b25fe495823d072e6b2c1536e57b6087f088dd783c8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "85a5dafc3b0d707b4a470836324e4faafcb9313b6470cb52b9c984fabc369447"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a5ccada81acc4a4e219740921c33ecc922c34b83de53e3f7dc343c0fa2c2f4c3"
    sha256 cellar: :any,                 arm64_linux:       "87876af5f3a92f1674cd8fc2f4cb27917f18a298fa75ed5f4ab6a9757b0b8be9"
    sha256 cellar: :any,                 x86_64_linux:      "900c7faaf73fb3153d6bff714ba6d550470f84c0f96c7010c54f670b80c6e902"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", "--locked"
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/llmfit --version")
    assert_match(/Found \d+ model\(s\)/i, shell_output("#{bin}/llmfit search llama"))
  end
end
