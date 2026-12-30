class Lazymake < Formula
  desc "Modern TUI for Makefiles"
  homepage "https://lazymake.vercel.app/"
  url "https://github.com/rshelekhov/lazymake/archive/refs/tags/v0.6.0.tar.gz"
  sha256 "485d3ec8d1cbe0804615e1df706ca2e31ba0866642e1b02d9e4b9a12faac569f"
  license "MIT"

  bottle do
    manifest_sha256 "31ea8a64b6e1abaac47ab73e7c770fe2abdbd6f1db631f20fc65b1b1fa429cd6"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a9c29d1b207a303a2ab3e3109fc36968709ab078fcece48ff0cb569d12d15946"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a9c29d1b207a303a2ab3e3109fc36968709ab078fcece48ff0cb569d12d15946"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a9c29d1b207a303a2ab3e3109fc36968709ab078fcece48ff0cb569d12d15946"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a452ee5f2780fa7c6b8ba34da7252f57df6bc20e418654fae4d77828ea3c2d9a"
    sha256 cellar: :any,                 x86_64_linux:      "12093ae41ddbede51062488a751f699468f3f05f1b88eea425ed6f2ff1b93136"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/lazymake"
  end

  test do
    # lazymake is a TUI, to verify the command is working we check the help output
    assert_match "Usage:", shell_output("#{bin}/lazymake --help")
  end
end
