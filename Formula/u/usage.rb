class Usage < Formula
  desc "Tool for working with usage-spec CLIs"
  homepage "https://usage.jdx.dev/"
  url "https://github.com/jdx/usage/archive/refs/tags/v7.5.0.tar.gz"
  sha256 "85131fc0a2a55e7756b46d543b80a6531ec211f1921d4694cfba7b64ed7cf8b6"
  license "MIT"
  compatibility_version 1
  head "https://github.com/jdx/usage.git", branch: "main"

  bottle do
    manifest_sha256 "df14a5d74166f95d92664ed54a53f291f4d7a00ca6d1a4cc31cc8708e7f2e953"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "00fd54209087fd37499388502e85f806be263dcb5cc52c5b1dded82986394a51"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f0d07b58cc302f8619173801472368eb3a4de5002b9fdf1529a3af6736a0ca3a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fe6ad873df8df4ba3a861b5c755f224e9decc23969fa338710d7335363d9b17d"
    sha256 cellar: :any,                 arm64_linux:       "2c4a47ccc9943dcfaa1e653fd6cec93ea7827f81e4a990bdad169306ad4d7a27"
    sha256 cellar: :any,                 x86_64_linux:      "d4583132a86c3d110bb32471856181b0310ca8d6e97710be680383d4479bddf7"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "cli")
    man1.install "cli/assets/usage.1"
    generate_completions_from_executable(bin/"usage", "--completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/usage --version").chomp
    assert_equal "--foo", shell_output("#{bin}/usage complete-word --spec 'flag \"--foo\"' -- --f").chomp
  end
end
