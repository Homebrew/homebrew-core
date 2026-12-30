class Prr < Formula
  desc "Mailing list style code reviews for github"
  homepage "https://github.com/danobi/prr"
  url "https://github.com/danobi/prr/archive/refs/tags/v0.21.0.tar.gz"
  sha256 "891d8b2bc0397027e909750ac7891ca3d6e215acab59a48d5b2da35e60b45b8c"
  license "GPL-2.0-or-later"
  revision 2
  head "https://github.com/danobi/prr.git", branch: "master"

  bottle do
    manifest_sha256 "2f8441fd95980695988291c26cc9e09514b8bdce364ab02b5fa2d72ea7e3d2ef"
    sha256 cellar: :any, arm64_golden_gate: "33ebaf474fbe15fe58f212ebfd665143b1e9f0e0206fa163f94d2d034332944a"
    sha256 cellar: :any, arm64_tahoe:       "f617a5b2c66edeb0ec30113b37daa15bb9e958c02e572375d6f9063aaa8184bf"
    sha256 cellar: :any, arm64_sequoia:     "d9a77cb08161e0d7edfb917eca8f5f45c1d73915eb70e0155962d8994187480d"
    sha256 cellar: :any, arm64_linux:       "5d3e98070a4c95652ee2f3737ad9acc12bb23f654d226e8f8ac90a6cf2f83051"
    sha256 cellar: :any, x86_64_linux:      "74c0a196759ef98a3f8c0d540c8f91dfb276a2675f103d560fd64ed8b07419c0"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  # Support libgit2 2.0
  patch do
    url "https://github.com/danobi/prr/commit/45fc537466a359a6fd1502eac6a2808b9d72050b.patch?full_index=1"
    sha256 "bc46ab8e33dd9a0f29e01aeaf1a3aadb063408704c7361c03903b6706c19a74c"
    type :unofficial
    resolves "https://github.com/danobi/prr/pull/84"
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
