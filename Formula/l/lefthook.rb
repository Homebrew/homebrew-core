class Lefthook < Formula
  desc "Fast and powerful Git hooks manager for any type of projects"
  homepage "https://github.com/evilmartians/lefthook"
  url "https://github.com/evilmartians/lefthook/archive/refs/tags/v2.3.2.tar.gz"
  sha256 "bf5d73e74d0e6fdfe0590581f90c98eee5510960db1151221317fccbe8e8e267"
  license "MIT"
  head "https://github.com/evilmartians/lefthook.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "e1086576d36bd58cecdd9156dc5c30b13d7e64d05ff101969adf7c4e8e9c09a6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6928b04250b419034090ca405af1fb13c8b74207b0063f1515d925794bcf93c6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6928b04250b419034090ca405af1fb13c8b74207b0063f1515d925794bcf93c6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6928b04250b419034090ca405af1fb13c8b74207b0063f1515d925794bcf93c6"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0f09da0f80a4ef3fb6493b999da65e70267a80a498f34f58ae6a779e4a621ea4"
    sha256 cellar: :any,                 x86_64_linux:      "f5a5ee0755aad4dc67cba5cdca11bb67d2a70598f3f39b07a298373c349b89f9"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(tags: "no_self_update")

    generate_completions_from_executable(bin/"lefthook", "completion")
  end

  test do
    system "git", "init"
    system bin/"lefthook", "install"

    assert_path_exists testpath/"lefthook.yml"
    assert_match version.to_s, shell_output("#{bin}/lefthook version")
  end
end
