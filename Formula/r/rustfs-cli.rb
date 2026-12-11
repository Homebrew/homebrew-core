class RustfsCli < Formula
  desc "S3-compatible command-line client written in Rust"
  homepage "https://github.com/rustfs/cli"
  url "https://github.com/rustfs/cli/archive/refs/tags/v0.1.39.tar.gz"
  sha256 "668406d6bd7fd80e005e4cd09fca907ff1fb667ee74c209bd967a66080b97252"
  license "Apache-2.0"
  head "https://github.com/rustfs/cli.git", branch: "main"

  bottle do
    manifest_sha256 "92f041eb4aed2489dc24a8c3cddf89e1fce8b345bf74c85fa8137a111bda1d32"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "06c5825dd2335275d430c3773048d114d50c4b5b6d064a868c3e8be1034622d8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "27355f63078564b536c061646ed19ea44b77165ed604708ae70ba2fb0fa5da31"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "ea3c457f1a24e43ce6f47ab2e8141a166e2222cb4a43d6dfefa5d0286831debc"
    sha256 cellar: :any,                 arm64_linux:       "f36eb01b89aefbd88b50c24168b95b014bd8e185d129e76079bccf9e00e382da"
    sha256 cellar: :any,                 x86_64_linux:      "dd8ae6ffea8c3e99dda15714fd6b70f94874f4072a3b77fa0e4ce749742b2937"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/cli")
    generate_completions_from_executable(bin/"rc", "completions", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rc --version")
    assert_match "Alias 'test' configured successfully", shell_output("#{bin}/rc alias set --anonymous test http://localhost:9000")
    list = JSON.parse shell_output("#{bin}/rc alias list --json")
    assert_equal "test", list["aliases"][0]["name"]
    assert_equal "http://localhost:9000", list["aliases"][0]["endpoint"]
    assert_equal "anonymous", list["aliases"][0]["auth_mode"]
  end
end
