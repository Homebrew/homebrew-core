class Youtubedr < Formula
  desc "Download Youtube Video in Golang"
  homepage "https://github.com/kkdai/youtube"
  url "https://github.com/kkdai/youtube/archive/refs/tags/v2.12.0.tar.gz"
  sha256 "55f607a708052e3df8e2df5f190574ee75e0dc51656c8e3dd3791ab84f91517d"
  license "MIT"

  bottle do
    manifest_sha256 "6c00e753c09936ce2b347365ba5f3ff67013b934b4a17b42581fa37fa2571a8e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "b05f22ccdd0b1366c7dbe5f1119d327c699508b5729adb7c75dbd9ac1617c3ec"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b05f22ccdd0b1366c7dbe5f1119d327c699508b5729adb7c75dbd9ac1617c3ec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "b05f22ccdd0b1366c7dbe5f1119d327c699508b5729adb7c75dbd9ac1617c3ec"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "c630ce12efdb4141fbbefe8388f3e5801b846a8b5904fe447d98c5852b7d06d0"
    sha256 cellar: :any,                 x86_64_linux:      "503b400fb29dc5d1a37b2f364303f0c455fbd5ab5f22c80d4d535c043837b127"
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
