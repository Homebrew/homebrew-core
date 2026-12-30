class Cocogitto < Formula
  desc "Conventional Commits toolbox"
  homepage "https://docs.cocogitto.io/"
  url "https://github.com/cocogitto/cocogitto/archive/refs/tags/7.0.0.tar.gz"
  sha256 "cc00dacf1dd12b63976b0ca3c4ec383f902a95ed148968ccd35d9a174f66966f"
  license "MIT"
  revision 1

  bottle do
    manifest_sha256 "d5a32fb666d86cd7e65ae4b4ba91e6d4c5f3788b4bb5224cc912cff9d9a253ce"
    sha256 cellar: :any, arm64_golden_gate: "1d4483faa86e362d80602c2a27d9373b49ffaaac03da7759b49ea2dc3891f280"
    sha256 cellar: :any, arm64_tahoe:       "b1caebcc95bb7c2947843ab7af4547794c75c0f0a1411f1c0bf9bfbddeb00a15"
    sha256 cellar: :any, arm64_sequoia:     "e163829930e156a9e968df6217a90c3508802d4a2c6d130ac7794c9388e5ab05"
    sha256 cellar: :any, arm64_linux:       "8dab4e489e32be4c6925cef5440cb6918a2d5e1ca40ef652b4308943887ad42e"
    sha256 cellar: :any, x86_64_linux:      "8da454b47290fec37c8c1332dac5cb49d12847eca8550cf95bb842945f8c0c73"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/cocogitto/cocogitto/pull/606

  conflicts_with "cogapp", "cog", because: "both install `cog` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args(path: "crates/cocogitto")
    generate_completions_from_executable(bin/"cog", "generate-completions")

    system bin/"cog", "generate-manpages", buildpath
    man1.install Dir["*.1"]
  end

  test do
    # Check that a typical Conventional Commit is considered correct.
    system "git", "init", "--initial-branch=main"
    (testpath/"some-file").write("")
    system "git", "add", "some-file"
    system "git", "config", "user.name", "'A U Thor'"
    system "git", "config", "user.email", "author@example.com"
    system "git", "commit", "-m", "chore: initial commit"
    assert_equal "No errored commits", shell_output("#{bin}/cog check 2>&1").strip

    require "utils/linkage"
    library = dep("libgit2").opt_lib/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"cog", library),
           "No linkage with #{library.basename}! Cargo is likely using a vendored version."
  end
end
