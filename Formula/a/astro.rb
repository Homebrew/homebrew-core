class Astro < Formula
  desc "To build and run Airflow DAGs locally and interact with the Astronomer API"
  homepage "https://www.astronomer.io/"
  url "https://github.com/astronomer/astro-cli/archive/refs/tags/v1.48.1.tar.gz"
  sha256 "79a8e4298eb0fc772e3a63f38a59eb6c05dd695820e71b2e3e7803f3c22551cf"
  license "Apache-2.0"
  head "https://github.com/astronomer/astro-cli.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "30a0c65e839205a9e66935508431e7e0c8c78a4672171c52138cb65e40d00a31"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5e65b8c7d5fb047361d9dfc94571787f7826f3b15eb31271a32722c8ffa30bb4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b06cde6b1f47e9c4070b3e9554e4de1e31c283223a8d49cf3b4c9f39cae3bdca"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4a906d0a1633d902335a0ada210f1c2e47557dbedcc6c2dee34439e98c7484d2"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "8038b37411419b74435e83f8872b03f1d2375198254f99c4209aaa60afa5ef1b"
    sha256 cellar: :any,                 x86_64_linux:      "385b54492bd2bb66cc2785b2878d7498d8231200e507431857dd7a822b38e6b8"
  end

  depends_on "go" => :build

  on_macos do
    depends_on "podman"
  end

  # `test do` block queries updates.astronomer.io
  allow_network_access! :test

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(ldflags: "-X github.com/astronomer/astro-cli/version.CurrVersion=#{version}")

    generate_completions_from_executable(bin/"astro", shell_parameter_format: :cobra)
  end

  test do
    version_output = shell_output("#{bin}/astro version")
    assert_match("Astro CLI Version: #{version}", version_output)

    mkdir testpath/"astro-project"
    cd testpath/"astro-project" do
      run_output = shell_output("#{bin}/astro config set -g container.binary podman")
      assert_match "Setting container.binary to podman successfully", run_output
      run_output = shell_output("#{bin}/astro dev init")
      assert_match "Initialized empty Astro project", run_output
      assert_path_exists testpath/".astro/config.yaml"
    end

    run_output = pipe_output("#{bin}/astro login astronomer.io --token-login=test", "test@invalid.io", 1)
    assert_match(/^Welcome to the Astro CLI*/, run_output)
  end
end
