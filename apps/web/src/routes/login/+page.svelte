<script lang="ts">
  import { goto } from '$app/navigation';
  import { authClient } from '$lib/auth-client';

  let email = $state('');
  let password = $state('');
  let errorMessage = $state('');
  let isSubmitting = $state(false);

  async function submit(event: SubmitEvent) {
    event.preventDefault();
    errorMessage = '';
    isSubmitting = true;

    try {
      const result = await authClient.signIn.email({
        email: email.trim(),
        password
      });

      if (result.error) {
        errorMessage = 'The email address or password is not correct.';
        return;
      }

      await goto('/');
    } catch {
      errorMessage = 'Sign-in is unavailable. Please try again.';
    } finally {
      isSubmitting = false;
    }
  }
</script>

<svelte:head>
  <title>Sign in | Library of Things</title>
  <meta name="description" content="Sign in to your Library of Things account." />
</svelte:head>

<main class="auth-layout">
  <section class="auth-panel" aria-labelledby="login-title">
    <a class="back-link" href="/">Library of Things</a>
    <h1 id="login-title">Sign in</h1>
    <p>Use your email address and password to access your account. We recommend using a password manager.</p>

    <form onsubmit={submit}>
      <label for="email">Email address</label>
      <input
        id="email"
        name="email"
        type="email"
        autocomplete="email"
        required
        bind:value={email}
      />

      <label for="password">Password</label>
      <input
        id="password"
        name="password"
        type="password"
        autocomplete="current-password"
        required
        bind:value={password}
      />

      {#if errorMessage}
        <p class="form-error" role="alert">{errorMessage}</p>
      {/if}

      <button type="submit" disabled={isSubmitting}>
        {isSubmitting ? 'Signing in…' : 'Sign in'}
      </button>
    </form>

    <p>New to the Library of Things? <a href="/register">Create an account</a>.</p>
  </section>
</main>
