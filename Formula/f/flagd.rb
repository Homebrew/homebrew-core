class Flagd < Formula
  desc "Feature flag daemon with a Unix philosophy"
  homepage "https://flagd.dev"
  url "https://github.com/open-feature/flagd.git",
      tag:      "flagd/v0.20.0",
      revision: "bce8a60faec800a8e8c569f05a4c6561297abfbb"
  license "Apache-2.0"
  head "https://github.com/open-feature/flagd.git", branch: "main"

  # The upstream repository contains tags like `core/v1.2.3`,
  # `flagd-proxy/v1.2.3`, etc. but we're only interested in the `flagd/v1.2.3`
  # tags. Upstream only appears to mark the `core/v1.2.3` releases as "latest"
  # and there isn't usually a notable gap between tag and release, so we check
  # the Git tags.
  livecheck do
    url :stable
    regex(%r{^flagd/v?(\d+(?:[.-]\d+)+)$}i)
  end

  bottle do
    manifest_sha256 "fd2470ba4edb4c652052719ad59dbfff683932699267b6434cbe897dcd628f2c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5f465eb4a551b44b894d6b28db1fa042c9902a54798283b3bb3592101c3a0e9e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0e73fdad55a65b93e0debc948c0e4ea34e2c5797b5705c710fc8cc010a7724d1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a0b13e1ef691450f92fc6b976e9800930990064302e0c5c91629aef625afcaab"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "e39a5b22fea8fe84203291f5acee7370a333d6e7aa53a1c1b0f08727164b5b59"
    sha256 cellar: :any,                 x86_64_linux:      "451166c31fb98e696fe6c75fdb627769d4370b87de1885ffa289f61b373815f9"
  end

  depends_on "go" => :build

  # `test do` block runs a local flagd server with flags from a remote URL
  allow_network_access! :test

  def fetch
    ENV["GOPRIVATE"] = "buf.build/gen/go"
    system "make", "workspace-init"
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[
      -X main.version=#{version}
      -X main.commit=#{Utils.git_head}
      -X main.date=#{time.iso8601}
    ]

    system "go", "build", *std_go_args(ldflags:), "./flagd/main.go"
    generate_completions_from_executable(bin/"flagd", shell_parameter_format: :cobra)
  end

  test do
    port = free_port
    json_url = "https://raw.githubusercontent.com/open-feature/flagd/main/config/samples/example_flags.json"
    resolve_boolean_command = <<~BASH
      curl \
      --request POST \
      --data '{"flagKey":"myBoolFlag","context":{}}' \
      --header "Content-Type: application/json" \
      localhost:#{port}/schema.v1.Service/ResolveBoolean
    BASH

    with_test_process(bin/"flagd", "start", "-f", json_url, "-p", port.to_s) do
      sleep 3
      assert_match(/true/, shell_output(resolve_boolean_command))
    end
  end
end
