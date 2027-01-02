class Tuicr < Formula
  desc "Code review TUI with vim keybindings"
  homepage "https://tuicr.dev/"
  url "https://github.com/agavra/tuicr/archive/refs/tags/v0.32.0.tar.gz"
  sha256 "d8ba51948683638128f2b41cf68ae6706d271a8a6def574bb183218356ae44f8"
  license "MIT"
  head "https://github.com/agavra/tuicr.git", branch: "main"

  bottle do
    manifest_sha256 "1d9df92e49f3ac5a2f7d485d1f0b397b659b2e5790d45b2d89190110b8d361a7"
    sha256 cellar: :any, arm64_golden_gate: "0eb68bc6c024861ee6f72fad63c965227c18de567ce517face27b7176f8caf93"
    sha256 cellar: :any, arm64_tahoe:       "86194b4f739cf5bae9815895de11ccb07988c9a790711d0460039022ed69ddf0"
    sha256 cellar: :any, arm64_sequoia:     "7f67dc0502b861d52461f81ac8af4aaef4f383a1f0b8ea11a9498f1bd648aeda"
    sha256 cellar: :any, arm64_linux:       "a0b827a3e55114a9747a59bf6e17fe8a28991162e742dc7199293375074c7a61"
    sha256 cellar: :any, x86_64_linux:      "c03f5a0d83dd7dba9faa68300a51b766854c169f4209c3b0495127ab4145e313"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/agavra/tuicr/pull/1121

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args
  end

  test do
    system "git", "init"
    system "git", "config", "user.name", "test"
    system "git", "config", "user.email", "test@example.com"
    (testpath/"test.txt").write("hello world\n")
    system "git", "add", "test.txt"
    system "git", "commit", "-m", "Initial commit"

    assert_equal "[]\n", shell_output("#{bin}/tuicr review list --all")

    require "utils/linkage"

    libraries = [
      dep("libgit2").opt_lib/shared_library("libgit2"),
    ]

    libraries.each do |library|
      assert Utils.binary_linked_to_library?(bin/"tuicr", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
