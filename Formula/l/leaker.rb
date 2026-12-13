class Leaker < Formula
  desc "Passive leak enumeration tool"
  homepage "https://github.com/vflame6/leaker"
  url "https://github.com/vflame6/leaker/archive/refs/tags/v1.9.3.tar.gz"
  sha256 "13a16cce08d60731af4698cd75f072cb8500a426ee516e793af4ecd061f056b4"
  license "MIT"
  head "https://github.com/vflame6/leaker.git", branch: "main"

  bottle do
    manifest_sha256 "35d09dcf10c87adc2220f88c79553bdee438e9a163f0b2fbf6f038ddd6c932a4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "49ae798a55a9f8d8f1846afd900571b69aab90f6d50e57b90a96c709070c6a89"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "49ae798a55a9f8d8f1846afd900571b69aab90f6d50e57b90a96c709070c6a89"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "49ae798a55a9f8d8f1846afd900571b69aab90f6d50e57b90a96c709070c6a89"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8cb63ae165bb9393f0e7873afde73bc1ff03270953d05c76312464765e8fbb19"
    sha256 cellar: :any,                 x86_64_linux:      "bf69b132d7efd5cf5651ab75935bedec9a1ebb6cca75176b2af002dd99efc82e"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X github.com/vflame6/leaker/cmd.VERSION=v#{version}"
    system "go", "build", *std_go_args(ldflags:)

    generate_completions_from_executable(bin/"leaker", "completion")
    (man1/"leaker.1").write Utils.safe_popen_read(bin/"leaker", "man")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/leaker --version")
    assert_match "proxynova", shell_output("#{bin}/leaker sources 2>&1")

    # Searching the local cache needs no network. The first search creates
    # the provider config and the cache.
    assert_empty shell_output("#{bin}/leaker domain example.com -s local -q")
    config_dir = if OS.mac?
      testpath/"Library/Application Support/leaker"
    else
      testpath/".config/leaker"
    end
    assert_path_exists config_dir/"provider-config.yaml"
    assert_path_exists config_dir/"leaker.db"
  end
end
