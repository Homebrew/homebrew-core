class Fastly < Formula
  desc "Build, deploy and configure Fastly services"
  homepage "https://www.fastly.com/documentation/reference/cli/"
  url "https://github.com/fastly/cli/archive/refs/tags/v18.0.0.tar.gz"
  sha256 "babbd2f2d752c1ee7c0dcc7aa4b309e27e286fb6acad8affc07f24247f2270ac"
  license "Apache-2.0"
  head "https://github.com/fastly/cli.git", branch: "main"

  bottle do
    manifest_sha256 "5f9385adfd4ac1b099bb283e5762ed6dfc1bbfb48d6d2abb53e320a46842621a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "3f8c0feecf632b5c6ca230393f372a0fededdd1c8f081adaaa7718b7c8058de1"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3f8c0feecf632b5c6ca230393f372a0fededdd1c8f081adaaa7718b7c8058de1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3f8c0feecf632b5c6ca230393f372a0fededdd1c8f081adaaa7718b7c8058de1"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4e8091bc2df6811079dd9b1123a69ee1c671f545b43f45d2d9af394e0d32d106"
    sha256 cellar: :any,                 x86_64_linux:      "fd050445c0bf0a772b4f205a7aa09dc78d18be3148e9668d9c33cb6aedb51328"
  end

  depends_on "go" => :build

  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    os = Utils.safe_popen_read("go", "env", "GOOS").strip
    arch = Utils.safe_popen_read("go", "env", "GOARCH").strip

    ldflags = %W[
      -X github.com/fastly/cli/pkg/revision.AppVersion=v#{version}
      -X github.com/fastly/cli/pkg/revision.GitCommit=#{tap.user}
      -X github.com/fastly/cli/pkg/revision.GoHostOS=#{os}
      -X github.com/fastly/cli/pkg/revision.GoHostArch=#{arch}
      -X github.com/fastly/cli/pkg/revision.Environment=release
    ]

    system "go", "build", *std_go_args(ldflags:), "./cmd/fastly"

    generate_completions_from_executable(bin/"fastly", shell_parameter_format: "--completion-script-",
                                                       shells:                 [:bash, :zsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/fastly version")

    ENV["FASTLY_API_TOKEN"] = "invalid-token"
    output = shell_output("#{bin}/fastly service list 2>&1", 1)
    assert_match "401 Unauthorized", output
  end
end
