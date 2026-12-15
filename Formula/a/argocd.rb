class Argocd < Formula
  desc "GitOps Continuous Delivery for Kubernetes"
  homepage "https://argoproj.github.io/cd/"
  url "https://github.com/argoproj/argo-cd.git",
      tag:      "v3.6.7",
      revision: "803c55c4f03d8800ec228b9c24dd302c23df2ec1"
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
    manifest_sha256 "c4ca4503dab35e9ead23ccadda51c9c52bc2ee23f9d631e3ddaff20636691647"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5539f429d53c970cc1d38ef60b75b15266d449756e0edd2d80f618ef8af293f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "aff8d9f9ea8803a8b700c1ae45ffc59da7dedb2244e47df6c9b8cb16f59a945f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "15325c98d24e0efee7d61a2bb1cfe075be652d91085e1936cd86318fb3ef9ec0"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dbd58b1204b97f3b7cc0c24e17889d75a80801bf6bedc73e8d541b6ee3a0ddd5"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "b2b03aad998a121009b80c6d3179b890f5a32385c18b83bbdf6db2690bbdebf8"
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
