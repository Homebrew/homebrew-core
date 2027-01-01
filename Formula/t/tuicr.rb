class Tuicr < Formula
  desc "Code review TUI with vim keybindings"
  homepage "https://tuicr.dev/"
  url "https://github.com/agavra/tuicr/archive/refs/tags/v0.32.0.tar.gz"
  sha256 "d8ba51948683638128f2b41cf68ae6706d271a8a6def574bb183218356ae44f8"
  license "MIT"
  head "https://github.com/agavra/tuicr.git", branch: "main"

  bottle do
    manifest_sha256 "8c403afe80655919f2deb3403db1a80cf49d8f76979ef38194eab2022510b875"
    sha256 cellar: :any, arm64_golden_gate: "90f61e0cb9702aa54d74b100dde15966a650b941e04f908ff436890df337aa9c"
    sha256 cellar: :any, arm64_tahoe:       "59aafd4164bcb85ff3eef17c3e5a16e6748be84658f1a2e39141efdc66355cd5"
    sha256 cellar: :any, arm64_sequoia:     "1ffd7c2339177aece1b55d65dee583486e3827c98c1eb1ee0adb5e78fe1be9fd"
    sha256 cellar: :any, arm64_linux:       "c7ff4cfcbae20d59f6ad6ac5d8cd62296fb8525d6591f1dadef2e76b4417ca74"
    sha256 cellar: :any, x86_64_linux:      "1a38e211f4ea9d65598a1d2042e5a5dcdb468bbb9120d55af3cc718f1331b01f"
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
