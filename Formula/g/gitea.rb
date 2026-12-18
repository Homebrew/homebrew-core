class Gitea < Formula
  desc "Painless self-hosted all-in-one software development service"
  homepage "https://about.gitea.com/"
  url "https://dl.gitea.com/gitea/28.5.0/gitea-src-28.5.0.tar.gz"
  sha256 "a607b4d3d08913d5e2000e646b0310edc1d62934a181d5443907aac4164cab9a"
  license "MIT"

  livecheck do
    url "https://dl.gitea.com/gitea/version.json"
    strategy :json do |json|
      json.dig("latest", "version")
    end
  end

  bottle do
    manifest_sha256 "d1ad9cbd39bfc7ee40ac50fa95b49abc268fd0edafac5990bd79a04809fd5259"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "bca4ae13d99db61ace89e9b5390524d0fa092437c2e10034a17af6fef97cd7eb"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5071fbfc8fc07233a333f936a652e297c4957d59ed1389fe8af8923fc05c397f"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d7a1e2ed82d3f60f6a9c78ff3f0a69db0c29cb53563a512aa0ec18e547e12303"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "90554ea095c4d20ea282042f1c4c5547c69f8c929bb0daf699f0d7f5fa9d068a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "3a042bfbfcc7398cb31afafa9e2755686ecf24bcee4a6dac5eb93af334ef27d8"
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
