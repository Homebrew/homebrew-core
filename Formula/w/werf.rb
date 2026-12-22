class Werf < Formula
  desc "Consistent delivery tool for Kubernetes"
  homepage "https://werf.io/"
  url "https://github.com/werf/werf/archive/refs/tags/v3.15.0.tar.gz"
  sha256 "6dfff8546967535b75c3c878bfd2ff315d9b6a0cfe8ddada134548e45244d9fc"
  license "Apache-2.0"
  head "https://github.com/werf/werf.git", branch: "main"

  # This repository has some tagged versions that are higher than the newest
  # stable release (e.g., `v1.5.2`) and the `GithubLatest` strategy is
  # currently necessary to identify the correct latest version.
  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "92442e9f64d27f7bac4c2857e250e694f1b2dec7b61674eab5df9daa1c6356ac"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "d677da2dd0dddc7034f77f308b31e609caa5131fc013dbb13cb9c7876a20ed3f"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "25b084e25e2691036763d3069a292d404e664acfe673fc15d47138d9ca8329a0"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "9ed44022ccf548b310d707bd270da800ce4cc45174d63da087a502c645cb2741"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "0423d148b8170eb4c2a31f1d7d981ba7fa5806828ea2ad989e097078114e78c0"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7bd67af00b8fe3fc61e28459e17fe16418f9a35420e2d5da71cea6a299c770ee"
  end

  depends_on "go" => :build

  on_linux do
    depends_on "btrfs-progs" => :build
  end

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ENV["CGO_ENABLED"] = "1"

    ldflags = %W[-X github.com/werf/werf/v3/pkg/werf.Version=#{version}]
    tags = %w[dfrunsecurity dfrunnetwork dfrunmount dfssh containers_image_openpgp]
    if OS.linux?
      ldflags += %w[-linkmode external -extldflags=-static]
      tags += %w[osusergo exclude_graphdriver_devicemapper netgo no_devmapper static_build]
    end

    system "go", "build", *std_go_args(ldflags:, tags:), "./cmd/werf"

    generate_completions_from_executable(bin/"werf", shell_parameter_format: :cobra)
  end

  test do
    werf_config = testpath/"werf.yaml"
    werf_config.write <<~YAML
      configVersion: 1
      project: quickstart-application
      ---
      image: vote
      dockerfile: Dockerfile
      context: vote
      ---
      image: result
      dockerfile: Dockerfile
      context: result
      ---
      image: worker
      dockerfile: Dockerfile
      context: worker
    YAML

    output = <<~YAML
      - image: result
      - image: vote
      - image: worker
    YAML

    system "git", "init"
    system "git", "add", werf_config
    system "git", "commit", "-m", "Initial commit"

    assert_equal output,
                 shell_output("#{bin}/werf config graph").lines.sort.join

    assert_match version.to_s, shell_output("#{bin}/werf version")
  end
end
