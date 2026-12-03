class Argocd < Formula
  desc "GitOps Continuous Delivery for Kubernetes"
  homepage "https://argoproj.github.io/cd/"
  url "https://github.com/argoproj/argo-cd.git",
      tag:      "v3.6.4",
      revision: "79451a971995f2e3d61cb6dd222755f78c172afd"
  license "Apache-2.0"

  # There can be a notable gap between when a version is tagged and a
  # corresponding release is created, so we check releases instead of the Git
  # tags. Upstream maintains multiple major/minor versions and the "latest"
  # release may be for an older version, so we have to check multiple releases
  # to identify the highest version.
  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases
  end

  bottle do
    manifest_sha256 "4eb45e7d989bfaee312029d997b0ea1c6ad3d75af47b24dae7613bdc1623531c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "082e09431cb572860505e976d129109572722dcf88ef67b4010ef8426ef1aa22"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "1ac26b7f4706c7f3b34ca23af693275b9b80498116f9e4c5daca29fbf95f7554"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1fafbc8505497a73839b2cb3176ccfaf5c4a2a2649c1a2db21db3ccd81c9400e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "921b3ffc105436e617d2da10bb605abd3cf10e496f720df56e636a8cd22d3456"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4123dac124ffcd868683bba8c0986bcb61de2e61bd8038d60085c88876861198"
  end

  depends_on "corepack" => :build # requires newer `yarn`
  depends_on "go" => :build
  depends_on "node" => :build

  deny_network_access!

  def fetch
    ENV["COREPACK_ENABLE_DOWNLOAD_PROMPT"] = "0"

    system "go", "mod", "download"
    cd "ui" do
      system "pnpm", "install", "--frozen-lockfile"
    end
  end

  def install
    with_env(
      NODE_ENV:        "production",
      NODE_ONLINE_ENV: "online",
    ) do
      cd "ui" do
        system "pnpm", "run", "build"
      end
    end
    system "make", "cli-local", "GIT_TAG=v#{version}"
    bin.install "dist/argocd"

    generate_completions_from_executable(bin/"argocd", "completion")
  end

  test do
    assert_match "argocd controls an Argo CD server",
      shell_output("#{bin}/argocd --help")

    # Providing argocd with an empty config file returns the contexts table header
    touch testpath/"argocd-config"
    (testpath/"argocd-config").chmod 0600
    assert_match "CURRENT  NAME  SERVER\n",
      shell_output("#{bin}/argocd context --config ./argocd-config")
  end
end
