class Logdy < Formula
  desc "Web based real-time log viewer"
  homepage "https://logdy.dev"
  url "https://github.com/logdyhq/logdy-core/archive/refs/tags/v0.23.0.tar.gz"
  sha256 "0b10ff301867b6574aac2c4fa798b8ce8b3f7d0a31c10c4130b632aee8226aee"
  license "Apache-2.0"
  head "https://github.com/logdyhq/logdy-core.git", branch: "main"

  bottle do
    manifest_sha256 "5d6e9bf9dd65729e78992f9286601ae3ffe16670a409117ed39e6211c86efc0c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c0067ba9e29f675df23b703cb6ce319860dc3befad72c4813f44dcf1f2414182"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c0067ba9e29f675df23b703cb6ce319860dc3befad72c4813f44dcf1f2414182"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c0067ba9e29f675df23b703cb6ce319860dc3befad72c4813f44dcf1f2414182"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "ca8fa07b806aba956f42ddcda7c8fb1717dccb7d877f38e85073e88954693595"
    sha256 cellar: :any,                 x86_64_linux:      "8498f7df90d102091703bfca3d53ff36a0130dd9770a94cbe619802547700686"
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
