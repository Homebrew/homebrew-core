class LivekitCli < Formula
  desc "Command-line interface to LiveKit"
  homepage "https://livekit.io"
  url "https://github.com/livekit/livekit-cli/archive/refs/tags/v2.20.2.tar.gz"
  sha256 "6ee27198b12dac9ae8e782eb17491b5c192aacfe5c6ec651927030ea8ee44bf1"
  license "Apache-2.0"
  head "https://github.com/livekit/livekit-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    rebuild 1
    manifest_sha256 "172bdc30b5535e2f6906c502bb3483d223ecb25d85ba7c59e9e2115b8737deb3"
    sha256 cellar: :any, arm64_golden_gate: "2379545a0b270b0528030fce20e4c2228f8d83f66adfb69ce051937f79668bcd"
    sha256 cellar: :any, arm64_tahoe:       "b602593f89f6bc1ef69e769b27b03192711ef11735165f3dd2aae5b889683e19"
    sha256 cellar: :any, arm64_sequoia:     "6238aebf56d701aa95f9086c65be580e3530008884487ac738075413ceb9a4fc"
    sha256 cellar: :any, arm64_linux:       "0c01adaf2f56df96b3e204d61137ac5a614ccba68eaf297965802fedf7b965b2"
    sha256 cellar: :any, x86_64_linux:      "43753b74549454ca3c435128a3641aa510e19f622088e0c5bd0048b8d60c3044"
  end

  depends_on "go" => :build
  depends_on "pkgconf" => :build
  depends_on "portaudio"

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"
    system "go", "build", *std_go_args(tags: "portaudio_system", output: bin/"lk"), "./cmd/lk"

    bash_completion.install "autocomplete/bash_autocomplete" => "lk"
    zsh_completion.install "autocomplete/zsh_autocomplete" => "_lk"
    generate_completions_from_executable(bin/"lk", "generate-fish-completion",
                                         shell_parameter_format: :none, shells: [:fish])
  end

  test do
    output = shell_output("#{bin}/lk token create --list --api-key key --api-secret secret 2>&1")
    assert_match "valid for (mins): 5", output
    assert_match "lk version #{version}", shell_output("#{bin}/lk --version")
  end
end
