class Argocd < Formula
  desc "GitOps Continuous Delivery for Kubernetes"
  homepage "https://argoproj.github.io/cd/"
  url "https://github.com/argoproj/argo-cd.git",
      tag:      "v3.6.6",
      revision: "3d73af9026d331c8f939192cf76d7114dd39d8b7"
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
    manifest_sha256 "f9394995dfbc7d91660ade22cd2f647520543ab29cbe497d639cd95878f89ac7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0e8eabe831c14b3ffe0d0de7f104f66fc2574f66c8d1a91f890c31c7c28fd61c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "f36dc1303d2fbfe3657096a8d294067cc094d44645d133c534670d068e349976"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4a4db1ba06ba989f0ae802054fd7998f8c45bc8f5e2934a6609ba836c754ba9e"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4329468131e8db873228ed09531d386a854130708691bbb32ceda2b79af2eca8"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "4a8e49b41027d7271b75fc118bb36894718b4fd62f3e0f0e1565014f06566c23"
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
