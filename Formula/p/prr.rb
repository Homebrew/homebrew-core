class Prr < Formula
  desc "Mailing list style code reviews for github"
  homepage "https://github.com/danobi/prr"
  url "https://github.com/danobi/prr/archive/refs/tags/v0.22.0.tar.gz"
  sha256 "fe69ddf90509c5ac87275605697f9d1c7c7262c462e0e19bea3c44cb8b4b4709"
  license "GPL-2.0-or-later"
  head "https://github.com/danobi/prr.git", branch: "master"

  bottle do
    manifest_sha256 "e4aa9817f5838dd88091feb8546aadb160f1e56603854e5caa2da40abea9b29b"
    sha256 cellar: :any, arm64_golden_gate: "1386e711bb3b8fe2786b27bdf3d7e73ce1b88d1c9c562cc1199d5f8b23413cef"
    sha256 cellar: :any, arm64_tahoe:       "4cd9752e8532618a77c723475129faab621f94a8609cb727e35d6f440f9742a2"
    sha256 cellar: :any, arm64_sequoia:     "198cee6f1441df75914331cc52167ece42c68fc67f333afd0daa5059c6df2d3c"
    sha256 cellar: :any, arm64_linux:       "0951d4ee1e6b7228578f27d03f4f8fa02b9ddd10c0f8b9983b50814273b99d6a"
    sha256 cellar: :any, x86_64_linux:      "fc6014bb95bfd7774d7a34f22cc0da577783eb7b7ef639acd723925089f1fb46"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"

    # Specify GEN_DIR for shell completions and manpage generation
    ENV["GEN_DIR"] = buildpath

    system "cargo", "install", *std_cargo_args

    bash_completion.install "completions/prr.bash" => "prr"
    fish_completion.install "completions/prr.fish"
    zsh_completion.install "completions/_prr"
    man1.install Dir["man/*.1"]
  end

  test do
    require "utils/linkage"

    assert_match "Failed to read config", shell_output("#{bin}/prr get Homebrew/homebrew-core/6 2>&1", 1)

    library = dep("libgit2").opt_lib/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"prr", library),
           "No linkage with #{library.basename}! Cargo is likely using a vendored version."
  end
end
