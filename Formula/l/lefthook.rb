class Lefthook < Formula
  desc "Fast and powerful Git hooks manager for any type of projects"
  homepage "https://github.com/evilmartians/lefthook"
  url "https://github.com/evilmartians/lefthook/archive/refs/tags/v2.3.3.tar.gz"
  sha256 "e5dfe418bcacd852bdeb2f2b77a550650043c18f20232d4d192e3c7c3d982173"
  license "MIT"
  head "https://github.com/evilmartians/lefthook.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "19bacdfe6c498f0fcdbde3b815516cc17b2737c325e8623a8c8f55a73ff8e1e9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "055743570183506529c1bb42762b9f2d6558b6c25370eb7936e1bcaaf7e1b22b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "055743570183506529c1bb42762b9f2d6558b6c25370eb7936e1bcaaf7e1b22b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "055743570183506529c1bb42762b9f2d6558b6c25370eb7936e1bcaaf7e1b22b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "11ca98107e7820c04d3591538a5d5b0fe8f1f8066ed723bace31037beb070103"
    sha256 cellar: :any,                 x86_64_linux:      "1fac255a87498eca9d835ad62daa06b486d00081bf1324e2cbe2a92e2cfc853c"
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
