class Gitea < Formula
  desc "Painless self-hosted all-in-one software development service"
  homepage "https://about.gitea.com/"
  url "https://dl.gitea.com/gitea/29.0.0/gitea-src-29.0.0.tar.gz"
  sha256 "dd12c9ac166cccab15d21149967bec696505477a43b1140fe0af7521d0566834"
  license "MIT"

  livecheck do
    url "https://dl.gitea.com/gitea/version.json"
    strategy :json do |json|
      json.dig("latest", "version")
    end
  end

  bottle do
    manifest_sha256 "49feeda8bf2487fd201fa5b9c17343503669107bd6ff867efa23c3af7111800e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c121d8bdb5a2bc1696fbaeba1998261f5369e8ae4d0cffb8f2319ec1c603d43e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ca759789fd5c018e0ed4f7654f3dc18732e5bedc0378cad0a6037f02462dbe21"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c0c991010df16d1d25c721f9447dcfd0d132d2d0c15990053ee32a5a61dae4d5"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7985f1d2e4ef3560761af14e3379ffcc7806777e56f2111289df4f060749ca5b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "dfaeb616954e598e59abc2fcf2bf539b6a8cb9b27e3809e1b64acd58296fe3e4"
  end

  head do
    url "https://github.com/go-gitea/gitea.git", branch: "main"

    depends_on "node" => :build
    depends_on "pnpm" => :build
  end

  depends_on "go" => :build

  uses_from_macos "sqlite"

  allow_network_access! :test

  def install
    ENV["TAGS"] = "bindata sqlite sqlite_unlock_notify"
    system "make", "build"
    bin.install "gitea"
    system bin/"gitea", "docs", "--man", "-o", "gitea.1"
    man1.install "gitea.1"
    generate_completions_from_executable(bin/"gitea", shell_parameter_format: :cobra, shells: [:bash, :fish, :zsh])
  end

  service do
    run [opt_bin/"gitea", "web", "--work-path", var/"gitea"]
    keep_alive true
    log_path var/"log/gitea.log"
    error_log_path var/"log/gitea.log"
  end

  test do
    ENV["GITEA_WORK_DIR"] = testpath
    port = free_port

    with_test_process(bin/"gitea", "web", "--port", port.to_s, "--install-port", port.to_s) do
      output = shell_output("curl --silent --retry 5 --retry-connrefused http://localhost:#{port}/api/settings/api")
      assert_match "Go to default page", output

      output = shell_output("curl -s http://localhost:#{port}/")
      assert_match "Installation - Gitea: Git with a cup of tea", output

      assert_match version.to_s, shell_output("#{bin}/gitea -v")
    end
  end
end
