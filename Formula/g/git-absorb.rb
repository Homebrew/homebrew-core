class GitAbsorb < Formula
  desc "Automatic git commit --fixup"
  homepage "https://github.com/tummychow/git-absorb"
  url "https://github.com/tummychow/git-absorb/archive/refs/tags/0.9.0.tar.gz"
  sha256 "a0f74e6306d7fbd746d2b4a6856621d46a7f82e3e88b6bb8b6fc0480cf811f53"
  license "BSD-3-Clause"
  revision 1
  head "https://github.com/tummychow/git-absorb.git", branch: "master"

  bottle do
    manifest_sha256 "210b8f6c8de93a756d6ecb7d245bc76b5f87845d97bdb2fdcd6fe2fef38eddfd"
    sha256 cellar: :any, arm64_golden_gate: "88730fef8351af5a6eaf76636c2c2bbad2ef139abb4e99dbaa8de702ef0e4ed4"
    sha256 cellar: :any, arm64_tahoe:       "7cdf5f8078ed831c820551dbd3aa2078d926a629f4dc1d55a0ef9ea3ee44c67d"
    sha256 cellar: :any, arm64_sequoia:     "2e8cd7345c9042b3af7a50de36f388a4fe2493c1edc77e8fda06ff623343c322"
    sha256 cellar: :any, arm64_linux:       "653a95f7f86e4124acc90c1b9228d6009ba33a0adacf7c9ac43ebdd4093ad65b"
    sha256 cellar: :any, x86_64_linux:      "a4c87eec40ddaba9b46210268aefe2c795f767595676c9e5ffc114e3638f8192"
  end

  depends_on "asciidoctor" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2@1.9" # TODO: migrate to `libgit2`, https://github.com/tummychow/git-absorb/pull/221

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"git-absorb", "--gen-completions")
    cd "Documentation" do
      system "asciidoctor", "-b", "manpage", "git-absorb.adoc"
      man1.install "git-absorb.1"
    end
  end

  test do
    system "git", "init"
    (testpath/"test").write "foo"
    system "git", "add", "test"
    system "git", "commit", "--message", "Initial commit"

    (testpath/"test").delete
    (testpath/"test").write "bar"
    system "git", "add", "test"
    system "git", "absorb"

    require "utils/linkage"
    library = dep("libgit2").opt_lib/shared_library("libgit2")
    assert Utils.binary_linked_to_library?(bin/"git-absorb", library),
           "No linkage with #{library.basename}! Cargo is likely using a vendored version."
  end
end
