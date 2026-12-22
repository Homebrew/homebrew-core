class Onefetch < Formula
  desc "Command-line Git information tool"
  homepage "https://github.com/o2sh/onefetch"
  url "https://github.com/o2sh/onefetch/archive/refs/tags/3.5.0.tar.gz"
  sha256 "6536120c1d5d1a8a4de1aca8da58ed3b38fc8d54dfa93cb09e754cb8a9945fe3"
  license "MIT"
  head "https://github.com/o2sh/onefetch.git", branch: "main"

  bottle do
    manifest_sha256 "3f87408a04df6eda7e4f7ed88b9ad29c3c4224c53f84e19472d2d48346f595e8"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "22302dcbb181d76aee952dae3d5292c50a6a9d952a3d9cb81041cd627e9c72f9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5b7fb7b91a09ddebfc94f9b91fb11a3b34b0959ffab9baeb6c33cbd3ded616d1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9cdc45fc586f06c44b425bf46d929244ac8c904af827d4df5142089dc581f324"
    sha256 cellar: :any,                 arm64_linux:       "7ff0c0a2e1825334106d1d2d199ed4ef010accf531d56f725e6cde577b3dd762"
    sha256 cellar: :any,                 x86_64_linux:      "ff95a70bafc34ddf5f8cc6b65f634e3786dc9a3280f0e898569cf015f7555e5b"
  end

  # `cmake` is used to build `zlib`.
  # upstream issue, https://github.com/rust-lang/libz-sys/issues/147
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "zstd"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["ZSTD_SYS_USE_PKG_CONFIG"] = "1"

    system "cargo", "install", *std_cargo_args

    man1.install "docs/onefetch.1"
    generate_completions_from_executable(bin/"onefetch", "--generate")
  end

  test do
    system bin/"onefetch", "--help"
    assert_match "onefetch " + version.to_s, shell_output("#{bin}/onefetch -V").chomp

    system "git", "init"
    system "git", "config", "user.name", "BrewTestBot"
    system "git", "config", "user.email", "BrewTestBot@test.com"

    (testpath/"main.rb").write "puts 'Hello, world'\n"
    system "git", "add", "main.rb"
    system "git", "commit", "-m", "First commit"
    assert_match("Ruby (100.0 %)", shell_output(bin/"onefetch").chomp)
  end
end
