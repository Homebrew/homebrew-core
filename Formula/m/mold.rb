class Mold < Formula
  desc "Modern Linker"
  homepage "https://github.com/rui314/mold"
  url "https://github.com/rui314/mold/archive/refs/tags/v3.1.0.tar.gz"
  sha256 "316190e9f5cb3d022f530fd745da2f969d6fcbdc922c7fbd25416f0e608fb399"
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
    manifest_sha256 "862764d6f5f47c3631bc7c8bf0d696735a5e8145ac7a014ef88acfaa8656bf7d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "af6ce7a0c87d684dc7974b84a7a814cc137254b52d441383bca7d8227faf1a30"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "2b120d45cc992a80f2aa69b0b4263dbcdc84305da40cf58541ee87702bdce30e"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d8abedcc3d6ae3e415508e296b3f2025789e17dbe3b95bad79f7c6becb816b2f"
    sha256 cellar: :any,                 arm64_linux:       "285bebddb6e5aefebe1dd7fcedd95d65a199850eec457b1be8045bdaf0a4db46"
    sha256 cellar: :any,                 x86_64_linux:      "2edebafd292ea0d8f6f7efbf4f861c3ad2c3e8204ef3978dd043c35649e91fdb"
  end

  on_macos do
    depends_on "rust" => [:build, :test]
  end

  on_linux do
    depends_on "rust" => :build
    depends_on "zlib-ng-compat"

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
