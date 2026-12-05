class Lefthook < Formula
  desc "Fast and powerful Git hooks manager for any type of projects"
  homepage "https://github.com/evilmartians/lefthook"
  url "https://github.com/evilmartians/lefthook/archive/refs/tags/v2.3.1.tar.gz"
  sha256 "4e8d1a48f6b9a83693ce8c7c02b4eab84160a5c5483f9ed070a4d7a04899f074"
  license "MIT"
  head "https://github.com/evilmartians/lefthook.git", branch: "master"

  no_autobump! because: :bumped_by_upstream

  bottle do
    manifest_sha256 "1e4980f58a8f0ea0ef42baf02dc4fc39be9cd17c8b31f6fbcca303848d3b6e81"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "079a097d82b6a116d4b973473b6d24e4165f2342e7b951016094e643b260c245"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "079a097d82b6a116d4b973473b6d24e4165f2342e7b951016094e643b260c245"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "079a097d82b6a116d4b973473b6d24e4165f2342e7b951016094e643b260c245"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e5a14f4a55e9589c9b42842a4022d2d3bfe460243b6b1d9eea282acf1bef3939"
    sha256 cellar: :any,                 x86_64_linux:      "143cbc16199f6272f11c43c03230282284484eec87a76c9619a4fc4aa593e0c5"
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
