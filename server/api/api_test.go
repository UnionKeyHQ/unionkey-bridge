package api

import (
	"net/http"
	"net/http/httptest"
	"testing"
)

func TestCORSAllowsOriginlessHealthChecksOnly(t *testing.T) {
	handler := CORS(func(string) bool { return false })(http.HandlerFunc(
		func(w http.ResponseWriter, _ *http.Request) { w.WriteHeader(http.StatusOK) },
	))

	getRequest := httptest.NewRequest(http.MethodGet, "/", nil)
	getResponse := httptest.NewRecorder()
	handler.ServeHTTP(getResponse, getRequest)
	if getResponse.Code != http.StatusOK {
		t.Fatalf("originless GET: expected %d, got %d", http.StatusOK, getResponse.Code)
	}

	postRequest := httptest.NewRequest(http.MethodPost, "/", nil)
	postResponse := httptest.NewRecorder()
	handler.ServeHTTP(postResponse, postRequest)
	if postResponse.Code != http.StatusForbidden {
		t.Fatalf("originless POST: expected %d, got %d", http.StatusForbidden, postResponse.Code)
	}
}

// Test the origin validation
func TestOriginValidator(t *testing.T) {
	testcases := []struct {
		origin string
		allow  bool
	}{
		// Should be allowed
		{"https://trezor.io", true},
		{"https://foo.trezor.io", true},
		{"https://bar.foo.trezor.io", true},
		// Should be denied
		{"https://faketrezor.io", false},
		{"https://foo.faketrezor.io", false},
		{"https://foo.trezor.ioo", false},
		{"http://foo.trezor.io", false},
		// Localhost 8xxx and 5xxx should be allowed for local development
		{"https://localhost:8000", true},
		{"http://localhost:8000", true},
		{"http://localhost:8999", true},
		{"https://localhost:5000", true},
		{"http://localhost:5000", true},
		{"http://localhost:5999", true},
		{"http://localhost:3011", true},
		// Other ports denied
		{"http://localhost", false},
		{"http://localhost:1234", false},
		// for unionkey subdomains
		{"https://firmware.unionkey.io", true},
		{"http://firmware.unionkey.io", false},
		{"https://other.unionkey.io", true},
	}
	validator, err := corsValidator()
	if err != nil {
		t.Fatal(err)
	}
	for _, tc := range testcases {
		allow := validator(tc.origin)
		if allow != tc.allow {
			t.Errorf("Origin %q: expected %v, got %v", tc.origin, tc.allow, allow)
		}
	}
}
