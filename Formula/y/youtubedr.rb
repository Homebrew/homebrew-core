class Youtubedr < Formula
  desc "Download Youtube Video in Golang"
  homepage "https://github.com/kkdai/youtube"
  url "https://github.com/kkdai/youtube/archive/refs/tags/v2.11.1.tar.gz"
  sha256 "07cc036234d684a7906e579394fc6d2c7ea690bc5c567421bf68cd91cfac6d61"
  license "MIT"

  bottle do
    manifest_sha256 "799abb8445b655f1185853ca8d0634e24dacc7c460f0328ecfbfb1578496d1ab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "df54ef6041343546323a2203bfe2a74b12d102429ce3ae0ac41ae3bb34e4a132"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "df54ef6041343546323a2203bfe2a74b12d102429ce3ae0ac41ae3bb34e4a132"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "df54ef6041343546323a2203bfe2a74b12d102429ce3ae0ac41ae3bb34e4a132"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "56d187c021c3d3d03cf7c5ab3b5942ce1e140bab8a4500fffc83554e24a21247"
    sha256 cellar: :any,                 x86_64_linux:      "859c6b7f7b903f6de0875ae5d600438697161fe505ef96b443e73b0a3c7d2b03"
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
