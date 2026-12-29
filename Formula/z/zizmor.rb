class Zizmor < Formula
  desc "Find security issues in GitHub Actions setups"
  homepage "https://docs.zizmor.sh/"
  url "https://github.com/zizmorcore/zizmor/archive/refs/tags/v1.34.0.tar.gz"
  sha256 "a16f2567ba12c71a730156e49dd6dbe33093db69414e66640dee309c421c7c00"
  license "MIT"
  head "https://github.com/zizmorcore/zizmor.git", branch: "main"

  bottle do
    manifest_sha256 "1cab8b399c19b028a9ef8166e4f7488fc0521fc3271e7379605b42bcc1c92e29"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9eeb74df06680c6126fab1fbaba2dfef6121fa4ec7a4910508a0a890bd9810d5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1a724f33081fa261f12378c42b397039ca047d5a818391e68f1f07d6eb9c9402"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b5f239ca5b5b982d340d2149f2a215ae850aba8b0a3fc5e5e081c36853e9765d"
    sha256 cellar: :any,                 arm64_linux:       "bddade1e0c85617cb94c7f8bf6d4d2724271aa8b36bf947ffa285e499fb7c1b3"
    sha256 cellar: :any,                 x86_64_linux:      "24da8b423bdad3b384257f9238359de0b87d7dda5d4d46e783bae5b616861b88"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/zizmor")

    generate_completions_from_executable(bin/"zizmor", shell_parameter_format: "--completions=")
  end

  test do
    (testpath/"workflow.yaml").write <<~YAML
      on: push
      jobs:
        vulnerable:
          runs-on: ubuntu-latest
          steps:
            - name: Checkout
              uses: actions/checkout@v4
    YAML

    output = shell_output("#{bin}/zizmor --format plain #{testpath}/workflow.yaml", 14)
    assert_match "does not set persist-credentials: false", output
  end
end
