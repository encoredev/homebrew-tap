class Encore < Formula
  desc "Encore v2 CLI for building backend applications"
  homepage "https://encore.dev"
  license "MPL-2.0"

  # Keep the bundled libraries' @rpath IDs.  Everything in the archive loads
  # them by relative paths, and some (ICU's) have no header room for the
  # absolute IDs Homebrew would write instead.
  preserve_rpath

  release_version = "2.0.4"
  checksums = {
    "aarch64-apple-darwin" => "b1d1b44950fd92ec01272564040c8b59ee94ee2ceca7f68e8a969b0cf78068b2",
    "x86_64-apple-darwin" => "a90eda3f3b52be53997a95e2212c116d67c4aa4b3596c2d73b90d99f2d7df910",
    "aarch64-unknown-linux-gnu" => "666cab7657483e7878d633c09e63d39f824f0aadb159753f1e2d7cf4851e87f7",
    "x86_64-unknown-linux-gnu" => "50f83fef98ae6e9f7568e4429668a0e6a2c658a094839e465e55836f92641718",
  }

  arch = "aarch64"
  platform = "apple-darwin"
  on_intel do
    arch = "x86_64"
  end
  on_linux do
    platform = "unknown-linux-gnu"
  end
  target = "#{arch}-#{platform}"

  url "https://d2f391esomvqpi.cloudfront.net/v2/v#{release_version}/encore-#{target}.tar.gz"
  version release_version
  sha256 checksums.fetch(target)

  def install
    libexec.install Dir["*"]
    bin.install_symlink libexec/"bin/encore" => "encore"
    executable = bin/"encore"
    if quiet_system executable, "completion", "bash"
      generate_completions_from_executable(executable, "completion")
    end

    # `git push` to an encore:// remote runs git-remote-encore, which git
    # finds on PATH by that exact name, so only one formula can link it.
    # Another Encore formula's (v1's, or another channel's) pushes the same
    # way, so it is left in place; this formula's own, from the version being
    # upgraded, is replaced.
    linked = HOMEBREW_PREFIX/"bin/git-remote-encore"
    other_formula = linked.exist? && !linked.realpath.to_s.start_with?("#{HOMEBREW_CELLAR}/#{name}/")
    bin.install_symlink libexec/"bin/git-remote-encore" unless other_formula
  end

  def caveats
    <<~EOS
      Encore downloads its optional parts, such as the Postgres local databases
      run on and each language's runtime, when an app first needs them, and
      keeps them apart from this formula. To fetch what an app needs now, run
      in the app:
        encore component add
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/encore --version")
  end
end
