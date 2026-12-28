class Rustic < Formula
  desc "Fast, encrypted, and deduplicated backups powered by Rust"
  homepage "https://rustic.cli.rs"
  url "https://github.com/rustic-rs/rustic/archive/refs/tags/v0.12.1.tar.gz"
  sha256 "acf94079c95436066ebbb2a2626c1535aa6470cbc32c2f7ec82c44de70fa616b"
  license "Apache-2.0"
  head "https://github.com/rustic-rs/rustic.git", branch: "main"

  bottle do
    manifest_sha256 "94d0418bcda5f0cab298777d7f03dabc740c06ddb94e174f31d9431b54a1baff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "42da06cd236044d80b181e060d65945aa17bf22163a08ccd12546a37f0d82cce"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "59c40789c2fd6a331a2c0187aa5ac84cbe283400f43aa8a8e08a889c53abd701"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c687b2197a98e7b0fb41d6701da1acb6dbc96b92f812145488d3963417bf5702"
    sha256 cellar: :any,                 arm64_linux:       "5b1ceeeb65c85272ffaac638d758749f6ec2af570429e81098b877de48d4257f"
    sha256 cellar: :any,                 x86_64_linux:      "e576a97082f549c21f08073f6e155331889e97532599fab67e2b952448867ff3"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"rustic", "completions")
  end

  test do
    mkdir testpath/"rustic_repo"
    ENV["RUSTIC_REPOSITORY"] = testpath/"rustic_repo"
    ENV["RUSTIC_PASSWORD"] = "test"

    (testpath/"testfile").write("test test test")

    system bin/"rustic", "init"
    system bin/"rustic", "backup", "testfile"

    system bin/"rustic", "restore", "latest:testfile", testpath/"testfile_restore"
    assert compare_file testpath/"testfile", testpath/"testfile_restore"
  end
end
