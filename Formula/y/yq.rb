class Yq < Formula
  desc "Process YAML, JSON, XML, CSV and properties documents from the CLI"
  homepage "https://github.com/mikefarah/yq"
  url "https://github.com/mikefarah/yq/archive/refs/tags/v4.55.1.tar.gz"
  sha256 "5b1d6a76c9e2f86dc7b8440605de6416701fcfcd0749ddf98aef5dbd9dd16678"
  license "MIT"
  compatibility_version 1
  head "https://github.com/mikefarah/yq.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "323853bfd2b262f0c9d7bdb5dd3b1a519ba3b36b94cb230e3422b1cd07498406"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0426959d4541cabe3916b8232c12e06c9d77813d45f44b9e821b3771fccab8bb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0426959d4541cabe3916b8232c12e06c9d77813d45f44b9e821b3771fccab8bb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0426959d4541cabe3916b8232c12e06c9d77813d45f44b9e821b3771fccab8bb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "38e45325b09d82d9e8b20db92868742fc1ec6a76cadf0b1be1df1a36cc617e08"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a9df923466756cfeea35e0a1be5d01e62cfbe96bddee627c5d9c1f4ac46f39b9"
  end

  depends_on "go" => :build
  depends_on "pandoc" => :build

  conflicts_with "python-yq", because: "both install `yq` executables"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = OS.mac? ? "1" : "0"
    system "go", "build", *std_go_args

    # Install shell completions
    generate_completions_from_executable(bin/"yq", "shell-completion")

    # Install man pages
    system "./scripts/generate-man-page-md.sh"
    system "./scripts/generate-man-page.sh"
    man1.install "yq.1"
  end

  test do
    assert_equal "key: cat", shell_output("#{bin}/yq eval --null-input --no-colors '.key = \"cat\"'").chomp
    assert_equal "cat", pipe_output("#{bin}/yq eval .key -", "key: cat", 0).chomp
  end
end
