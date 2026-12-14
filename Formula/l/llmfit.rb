class Llmfit < Formula
  desc "Find what models run on your hardware"
  homepage "https://github.com/AlexsJones/llmfit"
  url "https://static.crates.io/crates/llmfit/llmfit-1.1.23.crate"
  sha256 "17717d1499901becb9113aa1128dd512dad870c4002dd72fc7b657b993709c67"
  license "MIT"
  head "https://github.com/AlexsJones/llmfit.git", branch: "main"

  bottle do
    manifest_sha256 "4760c4f5d897016e53ff35ea3938b1dc7a790d047662d6297bb4584c004b7f7a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9b91f9e7c2db756d014f3ab8287649c0553900021e1daff695fb6f08df3b2aab"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "535b762a56a834d69fa9b96f60058b369a1bf493233ba8ace3053dc0d1ef70f4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "aa6f33d53a70a94b1eda07705ded617892953ac05b7909af393badebce8476bc"
    sha256 cellar: :any,                 arm64_linux:       "041d291ccc03d46f9ded4e084a05e11f0f2f3381b78b3a8f48e050e42c2f8082"
    sha256 cellar: :any,                 x86_64_linux:      "908e427392c71f316f40e43d64fce77840ac264392ddc78ff28c425e7bd1c082"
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
