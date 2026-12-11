class Vfox < Formula
  desc "Version manager with support for Java, Node.js, Flutter, .NET & more"
  homepage "https://vfox.dev/"
  url "https://github.com/version-fox/vfox/archive/refs/tags/v1.1.1.tar.gz"
  sha256 "c4fff681a533705b3bbf7f3a4423b57db66c8efdf5f7ff6f2567186fb99dbae5"
  license "Apache-2.0"
  head "https://github.com/version-fox/vfox.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3b2cf1882d2db1a1440008402fbd198b5f338fb42096da58cf9faf999a18bcea"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "179d5c0498fc1e962eef8e020a3ecfd698798a3e52f1ad4026308739f50a509c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "179f3758fa4e619c9b4621366d5a3a3ad2439cf4b394306a7ee3efdcc2f5352f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e75bd63368d825ebc5b56fb5a3b5d8e66d04fb60a317ab872b4377adfc96fcb0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e7c6ee3738708e906ed1248430d832448fa89cc1a1c79d2ad9686e7c7fbcc4d5"
    sha256 cellar: :any,                 x86_64_linux:      "13d22e82683b817460b1cd1ab6d0a3e69d1f5fd022580e26ad13088c7328d6e5"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args

    bash_completion.install "completions/bash_autocomplete" => "vfox"
    zsh_completion.install "completions/zsh_autocomplete" => "_vfox"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/vfox --version")

    system bin/"vfox", "add", "golang"
    output = shell_output("#{bin}/vfox info golang")
    assert_match "Golang plugin, https://go.dev/dl/", output
  end
end
