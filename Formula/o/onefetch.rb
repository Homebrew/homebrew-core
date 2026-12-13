class Onefetch < Formula
  desc "Command-line Git information tool"
  homepage "https://github.com/o2sh/onefetch"
  url "https://github.com/o2sh/onefetch/archive/refs/tags/3.4.0.tar.gz"
  sha256 "2f265a3bfbf75a0dbe8bec3a0cb29b89b0f00f9a10473876c7214cefafa9aa3d"
  license "MIT"
  head "https://github.com/o2sh/onefetch.git", branch: "main"

  bottle do
    manifest_sha256 "84dc76ec3479f58c44dbb307078f8760e8e7432bc210b03284ac104d721eb760"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "91e99a99ae0ed924152717e68bba670c105a8ad9fb5f2d966ccf600131219c7f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "9e4c621cc9f5b9a7b3370d58b4b2341a8c03ebfc582782fdfa617afcffd22d60"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a96f8fa85ce242dcd25c74b3e6cc381479e9adbde947247595f58518fcf49fe1"
    sha256 cellar: :any,                 arm64_linux:       "47cf05e77f69dfc25bebb6261a5f04ea99bd507da4a333ed4f10354df19b2aa4"
    sha256 cellar: :any,                 x86_64_linux:      "c4992519b8b60f3af2a8dace619cefbac5eaa7abc934189334cf9e15438193dd"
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
