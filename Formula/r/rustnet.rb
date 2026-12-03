class Rustnet < Formula
  desc "Cross-platform network monitoring terminal UI with deep packet inspection"
  homepage "https://github.com/domcyrus/rustnet"
  url "https://github.com/domcyrus/rustnet/archive/refs/tags/v1.8.0.tar.gz"
  sha256 "86f4566f02f9266a33c24ed667d15f6f645a810d670f44fe59c113d98d9edd9e"
  license "Apache-2.0"
  head "https://github.com/domcyrus/rustnet.git", branch: "main"

  bottle do
    manifest_sha256 "28d2a446a6a7a4c5a2fe9e4f659918ced3ab72ad631e9eed13da117b6c5c050a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f240bd9eb77276a09a3b0d91fc52841a11d90af3d9787a978c0552bd5a6186fc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "11a7fa04c5fcef4589db393555054d4829347d67a1c48510fd56a6e6b52ff593"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0acc6abe6d41104933275d8ae7c3ff77b2d26bb44bad79dcb02cd922463d3d4c"
    sha256 cellar: :any,                 arm64_linux:       "780fd3499b108657c1a2f40e3583ebcac0fc80b24b57eabd70b35ec656dbb4cb"
    sha256 cellar: :any,                 x86_64_linux:      "f954fa72b6e481eb4bb77d8f2ade79ae7343a70275630b3dc16e23913476e49e"
  end

  depends_on "rust" => :build

  uses_from_macos "libpcap"

  on_linux do
    depends_on "llvm" => :build
    depends_on "pkgconf" => :build
    depends_on "elfutils"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["RUSTNET_ASSET_DIR"] = buildpath/"assets-generated"
    (buildpath/"assets-generated").mkpath

    if OS.linux?
      # Homebrew's compiler shim rewrites `clang` invocations to `gcc`, which
      # breaks libbpf-cargo's BPF compile step (it runs `clang -target bpf`,
      # an option gcc rejects). Surface the real clang from llvm in a shim
      # dir that we place first on PATH; regular C compiles still go through
      # Homebrew's gcc as intended.
      (buildpath/"bpf-clang").mkpath
      (buildpath/"bpf-clang"/"clang").make_symlink formula_opt_bin("llvm")/"clang"
      ENV.prepend_path "PATH", buildpath/"bpf-clang"
    end

    system "cargo", "install", *std_cargo_args

    asset_dir = buildpath/"assets-generated"
    bash_completion.install asset_dir/"rustnet.bash" => "rustnet"
    zsh_completion.install asset_dir/"_rustnet"
    fish_completion.install asset_dir/"rustnet.fish"
    man1.install asset_dir/"rustnet.1"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/rustnet --version")

    output = shell_output("#{bin}/rustnet --headless --log-level not-a-level 2>&1", 1)
    assert_match "Invalid log level", output
  end
end
