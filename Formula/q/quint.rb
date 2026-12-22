class Quint < Formula
  desc "Core tool for the Quint specification language"
  homepage "https://quint-lang.org"
  url "https://registry.npmjs.org/@informalsystems/quint/-/quint-0.35.0.tgz"
  sha256 "138ca6a9447bf485675e986c44388d1ba0bf06d9b7791023214faf4d63ceed7e"
  license "Apache-2.0"

  bottle do
    manifest_sha256 "172e5bc9d6f1563376cfea6f204734b11955e26b4f81eeee2c47cef020ad7a1e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7f5097812431675b629dec625caf8d4ed4e09ecf1eeb019c6a90abba6be1c47b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7f5097812431675b629dec625caf8d4ed4e09ecf1eeb019c6a90abba6be1c47b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4888de52bdbcb9077c8b76571ad3400d540763bd53119f793daa532d80070fbb"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "7f5097812431675b629dec625caf8d4ed4e09ecf1eeb019c6a90abba6be1c47b"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "7f5097812431675b629dec625caf8d4ed4e09ecf1eeb019c6a90abba6be1c47b"
  end

  depends_on "node"

  allow_network_access! :build

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/quint --version")

    (testpath/"bank.qnt").write <<~QNT
      module bank {
        var balances: str -> int
        pure val ADDRESSES = Set("alice", "bob", "charlie")

        action deposit(account, amount) = {
          balances' = balances.setBy(account, curr => curr + amount)
        }

        action withdraw(account, amount) = all {
          balances.get(account) >= amount,
          balances' = balances.setBy(account, curr => curr - amount),
        }

        action init = { balances' = ADDRESSES.mapBy(_ => 0) }

        action step = {
          nondet account = ADDRESSES.oneOf()
          nondet amount = 1.to(100).oneOf()
          any { deposit(account, amount), withdraw(account, amount) }
        }

        val no_negatives = ADDRESSES.forall(addr => balances.get(addr) >= 0)
      }
    QNT

    out = shell_output("#{bin}/quint compile bank.qnt")
    assert_match '"stage":"compiling"', out
    assert_match '"main":"bank"', out
  end
end
