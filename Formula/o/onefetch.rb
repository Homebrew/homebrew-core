class Onefetch < Formula
  desc "Command-line Git information tool"
  homepage "https://github.com/o2sh/onefetch"
  url "https://github.com/o2sh/onefetch/archive/refs/tags/3.6.0.tar.gz"
  sha256 "116492e31d24e9f3a69701c6ab2774cb8a43deeadb72aa7d953ec9f0f91a074b"
  license "MIT"
  head "https://github.com/o2sh/onefetch.git", branch: "main"

  bottle do
    manifest_sha256 "1753c8b1549b399c2d77e6d6073727fff68583f842cd4ee8bd86d78a6add8977"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "31669ed3874511d4ac08005eb7f9d796157aaa098fc51c3ddc34cec619b70d4c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d5df01cb08de3e6ee7654b326e23676b097a8733795daf48c822d995a3fa1f33"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "48dca969eea360a51a182bd4fc6d3c5744747983619b7eee3b0eb1a6789de7bc"
    sha256 cellar: :any,                 arm64_linux:       "4669c42ae4f2914266cf445f32ee616f46ea29ea3a6faff7e4d21e70987390b9"
    sha256 cellar: :any,                 x86_64_linux:      "30153cac3abaea9952b56dd9a1c5c03e63c486d43a9357947ef95e372d981f85"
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
