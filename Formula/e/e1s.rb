class E1s < Formula
  desc "TUI for managing AWS ECS, inspired by k9s"
  homepage "https://github.com/keidarcy/e1s"
  url "https://github.com/keidarcy/e1s/archive/refs/tags/v2.1.0.tar.gz"
  sha256 "6a538490725d87d0bc6855c28b4fb414edb617d17a2fca616163b3fc6681bf09"
  license "MIT"
  head "https://github.com/keidarcy/e1s.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_releases
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "5a8267cb8f4c444c3b040b74b703036f43bf266a4ff71c2be94f304ad3b7da97"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "17c98e8b41bf7094146381776a8ba893bdeeab9999fb3563b286cf0d010dad41"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "17c98e8b41bf7094146381776a8ba893bdeeab9999fb3563b286cf0d010dad41"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "17c98e8b41bf7094146381776a8ba893bdeeab9999fb3563b286cf0d010dad41"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "218eddb67b1eb5e1448a09e510693dda4cb712c5d40b5e93dc87be9319c79332"
    sha256 cellar: :any,                 x86_64_linux:      "dc4d7da2a771c2ae514147e8b8d708ebe3821c57a7042fb161e890652c97bc42"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/e1s"
  end

  test do
    ENV["AWS_REGION"] = "us-east-1"
    ENV["AWS_ACCESS_KEY_ID"] = "test"
    ENV["AWS_SECRET_ACCESS_KEY"] = "test"

    assert_match version.to_s, shell_output("#{bin}/e1s --version")

    output = shell_output("#{bin}/e1s --json --region us-east-1 2>&1", 1)
    assert_match "e1s failed to start, please check your aws cli credential and permission", output
  end
end
