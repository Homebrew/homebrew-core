class Gojq < Formula
  desc "Pure Go implementation of jq"
  homepage "https://github.com/itchyny/gojq"
  url "https://github.com/itchyny/gojq.git",
      tag:      "v0.12.21",
      revision: "d12562d5df5ce08fad7b6389861dd3fd9d50d5db"
  license "MIT"
  head "https://github.com/itchyny/gojq.git", branch: "main"

  bottle do
    manifest_sha256 "7a430962178f3bba026a96821352e447f442f7065142c3ac49d39224f0452837"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7cadc5f6990fc3686a95aaec657a658565b47e34d828410b5a31c96bdc5474f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7cadc5f6990fc3686a95aaec657a658565b47e34d828410b5a31c96bdc5474f5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "7cadc5f6990fc3686a95aaec657a658565b47e34d828410b5a31c96bdc5474f5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e7d4ee033fe3fbc972dd34310062a62cfd529090b7ebb89440a395ac6482c65f"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "8726f9adec2f9c3d31dd6ac159ae75069309c38fe4df0faca24615d224c317b8"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    revision = Utils.git_short_head
    ldflags = %W[-X github.com/itchyny/gojq/cli.revision=#{revision}]
    system "go", "build", *std_go_args(ldflags:), "./cmd/gojq"
    zsh_completion.install "_gojq"
  end

  test do
    assert_equal "2\n", pipe_output("#{bin}/gojq .bar", '{"foo":1, "bar":2}')
  end
end
