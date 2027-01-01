class RustfsCli < Formula
  desc "S3-compatible command-line client written in Rust"
  homepage "https://github.com/rustfs/cli"
  url "https://github.com/rustfs/cli/archive/refs/tags/v0.1.41.tar.gz"
  sha256 "fefeee81cd022fabdcf83f17bc665f7aa00ec2bc0c5e8782b81d80e6f69fda11"
  license "Apache-2.0"
  head "https://github.com/rustfs/cli.git", branch: "main"

  bottle do
    manifest_sha256 "2844cacdbe40a1b8719943fcb35aabd5a26910336ce9be6c985f95f1b29bfe9c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0f9247a7985f6eddf4fe22ed410585cf40cab7b4377fbb9f6cc0d04f61d1260d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c3c6021fb71531a23eba165e35334f3e22d3ffdce93483fb26b47348361ca003"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9a3e1d7f25f3aa50a5de709dbad46144dd85c839c6e864e38386843c3be888db"
    sha256 cellar: :any,                 arm64_linux:       "73c549b1a0ac4dbd24797b38b6d72c1824c227da150b59241e4a4516899ca0a1"
    sha256 cellar: :any,                 x86_64_linux:      "6e0e9b4669e8440bf5b408d12018269477fe8a02b270db2a63882632569ea3e9"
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
