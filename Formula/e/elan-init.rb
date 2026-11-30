class ElanInit < Formula
  desc "Lean Theorem Prover installer and version manager"
  homepage "https://github.com/leanprover/elan"
  url "https://github.com/leanprover/elan/archive/refs/tags/v4.5.0.tar.gz"
  sha256 "f0b93c73c35a67de16631ca129d0d59873ec14fe38300e0b0efa9dc0b416bd8c"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/leanprover/elan.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "1d4ea8f66a8f535cf054a74afa43a9e13ef421e60344999c8881fbfecc6248fe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c81c23fd9cac77851d6db37e069ffa7da63a47f8e18daa0be8aeabd3f349f8d4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0bd450db0c092787371c229dc6169d58a2c04a34aefdde0f3ab4b7fefe7adcbc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2d548af7121d8cb94100440443987189f5fef4f766f3ec30611b2f7ecdfb9eae"
    sha256 cellar: :any,                 arm64_linux:       "e2c51a17a100a53116b4b53326248e19accf08e0756c777edbe1bd5f2e7e8f94"
    sha256 cellar: :any,                 x86_64_linux:      "f5a4aaadd7188aaed6511512c7e65ac15034009b726e6ac0479d905c73b5ebcf"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "coreutils"
  depends_on "gmp"
  depends_on "openssl@4"

  uses_from_macos "bzip2"
  uses_from_macos "curl"

  on_linux do
    depends_on "xz"
    depends_on "zlib-ng-compat"
  end

  conflicts_with "lean-cli", because: "both install `lean` binaries"

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["RELEASE_TARGET_NAME"] = "homebrew-build"

    system "cargo", "install", *std_cargo_args(features: "no-self-update")

    %w[lean leanpkg leanchecker leanc leanmake lake elan].each do |link|
      bin.install_symlink "elan-init" => link
    end

    generate_completions_from_executable(bin/"elan", "completions")
  end

  test do
    ENV["ELAN_HOME"] = testpath/".elan"

    system bin/"elan-init", "-y", "--default-toolchain=leanprover/lean4:stable"
    (testpath/"hello.lean").write <<~LEAN
      def id' {α : Type} (x : α) : α := x

      inductive tree {α : Type} : Type
      | node : α → List tree → tree

      example (a b : Prop) : a ∧ b -> b ∧ a := by
          intro h; cases h with
          | intro ha hb => constructor; exact hb; exact ha
    LEAN
    system bin/"lean", testpath/"hello.lean"
    system bin/"lake", "help"
  end
end
