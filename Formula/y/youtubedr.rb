class Youtubedr < Formula
  desc "Download Youtube Video in Golang"
  homepage "https://github.com/kkdai/youtube"
  url "https://github.com/kkdai/youtube/archive/refs/tags/v2.11.0.tar.gz"
  sha256 "eb993f1c41ac99c980a94e60b2082db5185cf6ffb0b305290ea1c16145f0c97d"
  license "MIT"

  bottle do
    manifest_sha256 "f50bd3ae8db4c903d6acf8eb482e36d12e6d25818ddedbe27f752d7a50c28e5e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7c1e437e02b961a1440d918fb8c2a56ce0f250e78bde643e71bdb1e232e2c4a4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7c1e437e02b961a1440d918fb8c2a56ce0f250e78bde643e71bdb1e232e2c4a4"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7c1e437e02b961a1440d918fb8c2a56ce0f250e78bde643e71bdb1e232e2c4a4"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "52da37076e1520a4e75171df86dfbaa4205f9800a1a6a9d35563eeee59dc7ecb"
    sha256 cellar: :any,                 x86_64_linux:      "31e6bc7e86ac41bdc820aafa83c317ca0c81fe6acd78347973168d575ca220a7"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.version=#{version} -X main.date=#{time.iso8601}"
    system "go", "build", *std_go_args(ldflags:), "./cmd/youtubedr"

    generate_completions_from_executable(bin/"youtubedr", shell_parameter_format: :cobra)
  end

  test do
    version_output = pipe_output("#{bin}/youtubedr version").split("\n")
    assert_match(/Version:\s+#{version}/, version_output[0])

    output = pipe_output("#{bin}/youtubedr info https://www.youtube.com/watch?v=pOtd1cbOP7k 2>&1")
    if $CHILD_STATUS.exitstatus.nonzero? && ENV["HOMEBREW_GITHUB_ACTIONS"]
      # CI runners can be blocked by YouTube, https://github.com/kkdai/youtube/issues/336
      assert_match "youtube requires a sign-in to confirm you're not a bot", output
    else
      info_output = output.split("\n")
      assert_match "Title:       History of homebrew-core", info_output[0]
      assert_match "Author:      Rui Chen", info_output[1]
      assert_match "Duration:    13m15s", info_output[2]
    end
  end
end
