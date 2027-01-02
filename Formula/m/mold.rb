class Mold < Formula
  desc "Modern Linker"
  homepage "https://github.com/rui314/mold"
  url "https://github.com/rui314/mold/archive/refs/tags/v3.2.0.tar.gz"
  sha256 "8e1e64313d2fbb1f300de9e44ff5ca0dacf5891b31b052354008c454f458c8c2"
  license "MIT"
  head "https://github.com/rui314/mold.git", branch: "main"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check the "latest" release instead
  # of the Git tags.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "bbb7658877eafbd4110a7d1d9e961d574e74f9e2eb253c9e0d94efe900da07c7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e029c07389210b6d5f7e9d8e605b606036504115b788b2e65de74ebc18230d07"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2a1ba4897467801aee0f4a62f697d233258171b03e0eaffedfcd4b6f8bd104b7"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "177c0d959d0e667b4ea041853eaed9b472eb588085f0df4176a59238924bd313"
    sha256                               arm64_linux:       "8d6aeb69088005d5a1b0bb052dd058ad66f903a8e17d40d25528c65df89114f8"
    sha256                               x86_64_linux:      "4c749e7264399999cd29e00f31f613981c868a3ab805d2d3778eaf7650adf118"
  end

  on_macos do
    depends_on "rust" => [:build, :test]
  end

  on_linux do
    depends_on "rust" => :build

    # Some arch-aarch64-* tests depend on Clang. For instance:
    # https://github.com/rui314/mold/blob/v3.1.0/tests/elf/arch-aarch64-tlsle-ldst.sh#L121
    on_arm do
      depends_on "llvm" => :test
    end
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    # Keep Homebrew's search paths out of the embedded `mold-wrapper.so`.
    if !OS.mac? && (rpaths = ENV.delete("HOMEBREW_RPATH_PATHS"))
      ENV.append_to_rustflags "-C link-arg=-Wl,-rpath,#{rpaths}"
    end

    system "cargo", "install", *std_cargo_args(path: "cli")
    with_env(
      PREFIX:     prefix,
      LIBEXECDIR: libexec,
      MANDIR:     man,
      DOCDIR:     doc,
    ) do
      system "./install-mold.sh"
    end

    pkgshare.install "tests"
  end

  test do
    (testpath/"test.c").write <<~C
      int main(void) { return 0; }
    C

    linker_flag = case ENV.compiler
    when /^gcc(-(\d|10|11))?$/ then "-B#{libexec}/mold"
    when :clang, /^gcc-\d{2,}$/ then "-fuse-ld=mold"
    else odie "unexpected compiler"
    end

    system ENV.cc, linker_flag, "test.c"
    system "./a.out"

    if OS.mac?
      # Avoid mixing macOS and iOS Simulator SDK headers.
      ENV.delete "CPATH"

      ENV["mold"] = bin/"ld64.mold"

      tests = pkgshare.glob("tests/macho/*.sh")
      # The full test suite may not finish within five minutes on older macOS
      # versions, so we select a representative subset instead.
      patterns = %w[
        adhoc-codesign archive dead-strip dylib framework
        hello lto objc rpath rust
      ]
      tests.select! do |t|
        patterns.any? { |p| t.basename.to_s.include?(p) }
      end
    else
      # The ELF tests invoke ./mold directly or select the linker with -B.
      %w[mold ld].each { |name| ln_s bin/"mold", testpath/name }

      arch = Hardware::CPU.arch.to_s
      arch = "aarch64" if arch == "arm64"
      tests = pkgshare.glob("tests/elf/*.sh")
      tests.reject! do |t|
        name = t.basename.to_s
        name.start_with?("arch-") && !name.start_with?("arch-#{arch}-")
      end
    end

    tests.each { |t| system "bash", t }
  end
end
