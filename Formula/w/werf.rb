class Werf < Formula
  desc "Consistent delivery tool for Kubernetes"
  homepage "https://werf.io/"
  url "https://github.com/werf/werf/archive/refs/tags/v3.14.0.tar.gz"
  sha256 "b2b6027fe87047f483f5275ca94eb53c25fe2887fa3aea11aa21a12ef3507b89"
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
    manifest_sha256 "84193d610b2a992c58ea8c85851355335136e6b2ced0a7768073ac17c9709ddb"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "88c333cbe678f9ad42d35500c09c577ec2f33c7d3ac737813bd0014f1f357a75"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "73b45fbcb41bc1f757d75f1e603ba09a72d2800cd6c68cbf912e0c86afe6de65"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "69e6b3aab49810460446d23171a44f71c3a5a5772ed0f43787715981bd405a16"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2ff0bc1ceead94dae7207e370ce291b27345502b434b865524e9f13ec81e6ae8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "a3286d3c3fd6e9edcbce568fd74822170b520fbd46a191d27cd497582bf8163f"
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
