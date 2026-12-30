class GitWorkspace < Formula
  desc "Sync personal and work git repositories from multiple providers"
  homepage "https://github.com/orf/git-workspace"
  url "https://github.com/orf/git-workspace/archive/refs/tags/v1.11.0.tar.gz"
  sha256 "e2cf64219d6235a587448bef093224ceccc144697e2e3ebad2380236f2373404"
  license "MIT"
  revision 1
  head "https://github.com/orf/git-workspace.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "e49b035055d2580fb141bc57bb0d0f5b6959029d6d5e48e5dc789217b9acfda9"
    sha256 cellar: :any, arm64_golden_gate: "91ec2dd089e80cf07633d446dffa5fc4e994e41242c87f7bdbc45ad4c98185bf"
    sha256 cellar: :any, arm64_tahoe:       "2a3013e9b267376e4f9a9c0eceb9a502a563bb1db87f4e56cfcab2fb135d2c55"
    sha256 cellar: :any, arm64_sequoia:     "dcde274e677175d7a9175f9e0b6de6c0e185459a843b49a609b280a760b35605"
    sha256 cellar: :any, arm64_linux:       "e3d63db24f8039da786381471d32358d64960142ce5aa426c3e60701a5c89eda"
    sha256 cellar: :any, x86_64_linux:      "36627f3c63cbe92ae814a205b42afed9057aceab2ed66217735ce613e1c8f8c0"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libgit2"

  # Support libgit2 2.0
  patch do
    url "https://github.com/orf/git-workspace/commit/3db071f07acdb74eb48627d8e184e1e304c6bfe7.patch?full_index=1"
    sha256 "966924dd686be1502c490844c6f08b794c6eaccf400eaa48e1504ffeee6d0e8f"
    type :unofficial
    resolves "https://github.com/orf/git-workspace/pull/464"
  end

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["LIBGIT2_NO_VENDOR"] = "1"

    system "cargo", "install", *std_cargo_args
    ENV["GIT_WORKSPACE"] = buildpath
    generate_completions_from_executable(bin/"git-workspace", "completion")
  end

  test do
    require "utils/linkage"

    ENV["GIT_WORKSPACE"] = Pathname.pwd
    ENV["GITHUB_TOKEN"] = "foo"
    system bin/"git-workspace", "add", "github", "foo"
    assert_match 'provider = "github"', File.read("workspace.toml")
    output = shell_output("#{bin}/git-workspace update 2>&1", 1)
    assert_match "Error fetching repositories from Github user/org foo", output

    linked_libraries = [
      dep("libgit2").opt_lib/shared_library("libgit2"),
    ]
    linked_libraries.each do |library|
      assert Utils.binary_linked_to_library?(bin/"git-workspace", library),
             "No linkage with #{library.basename}! Cargo is likely using a vendored version."
    end
  end
end
