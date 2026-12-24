class Logdy < Formula
  desc "Web based real-time log viewer"
  homepage "https://logdy.dev"
  url "https://github.com/logdyhq/logdy-core/archive/refs/tags/v0.22.0.tar.gz"
  sha256 "8cf319605a747e09424e8ffbf6403f62b1c97e1d5abdcdaa119dc4acedd8ea6f"
  license "Apache-2.0"
  head "https://github.com/logdyhq/logdy-core.git", branch: "main"

  bottle do
    manifest_sha256 "2494fc5a69013d899cc4be1564066f28c6bf01e6ef6f5a27b1061acbd6159cf3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "951462bcf289aa63766f1ba3f64d0ded037a3018faa950d25a9f4eb062327bae"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "951462bcf289aa63766f1ba3f64d0ded037a3018faa950d25a9f4eb062327bae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "951462bcf289aa63766f1ba3f64d0ded037a3018faa950d25a9f4eb062327bae"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "bba531e3491241ecae1f754f92ae21b884f29512f46d928b38372caae7d23c61"
    sha256 cellar: :any,                 x86_64_linux:      "8c34b7cc5e44ccab53a6b5fff4036983c8d2b840c544cb5c280ff942081ec082"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.Version=#{version}")

    generate_completions_from_executable(bin/"logdy", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    r, _, pid = PTY.spawn("#{bin}/logdy stdin --port=#{port}")
    assert_match "Listen to stdin (from pipe)", r.readline
  ensure
    Process.kill("TERM", pid)
  end
end
