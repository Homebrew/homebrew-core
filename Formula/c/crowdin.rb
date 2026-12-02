class Crowdin < Formula
  desc "Command-line tool that allows to manage your resources with crowdin.com"
  homepage "https://support.crowdin.com/cli-tool/"
  url "https://github.com/crowdin/crowdin-cli/archive/refs/tags/5.6.1.tar.gz"
  sha256 "e8e7ee50c9fb739996d837c0e3c9a84e25708e29ddcc63615dcf8eb94b724335"
  license "MIT"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "63d86d114da0de1573e2448a37e5d7b835157e5fb926e67f15466206d6c8b4dc"
    sha256 arm64_golden_gate: "c432f690ed32d80c06a7941e3723f567667bc0e8180b3918511bd81edc668369"
    sha256 arm64_tahoe:       "3f64e57a01b41f42e3da497fa66f50e348d7ee641f26e0401f36aed6307480cd"
    sha256 arm64_sequoia:     "e1ce23878667a8c56e79473f105baa69d22655e634ee1de4bce1160c9c5e3c6f"
    sha256 arm64_linux:       "f68a87ed2d2e3f05f78a3b5fdd694056d4915816e19d4092130ad0b20d8f12db"
    sha256 x86_64_linux:      "4397bd502b0424bf3f3772e2c59b4caa85624324e0dad34b346c11725c51ac4a"
  end

  depends_on "bun" => :build

  on_linux do
    depends_on "icu4c@79"
  end

  deny_network_access! :test

  def install
    if OS.linux?
      bun_icu = Formula["bun"].dep("icu4c").to_formula
      icu = dep("icu4c").to_formula

      odie "Update icu4c dependency!" if bun_icu.name != icu.name
    end

    system "bun", "install", "--frozen-lockfile", "--ignore-scripts"
    system "bun", "run", "build"

    bin.install "dist/crowdin"
  end

  test do
    (testpath/"locale/en.json").write <<~JSON
      {"greeting": "Hello"}
    JSON

    (testpath/"crowdin.yml").write <<~YAML
      "project_id": "12"
      "api_token": "54e01--your-personal-token--2724a"
      "base_path": "."
      "base_url": "https://api.crowdin.com" # https://{organization-name}.crowdin.com

      "preserve_hierarchy": true

      "files": [
        {
          "source" : "/locale/*.json",
          "translation" : "/%two_letters_code%/%original_file_name%"
        }
      ]
    YAML

    assert_match "Your configuration file looks good",
      shell_output("#{bin}/crowdin config lint --config #{testpath}/crowdin.yml")

    rm testpath/"locale/en.json"

    assert_match "No source files found for '/locale/*.json' pattern",
      shell_output("#{bin}/crowdin config lint --config #{testpath}/crowdin.yml 2>&1", 2)
  end
end
