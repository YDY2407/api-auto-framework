import allure
import pytest


@allure.feature("用户信息模块")
class TestUserProfile:
    @pytest.mark.smoke
    def test_get_me_success(self, authed_client):
        allure.dynamic.title("USER_001 - 已登录用户获取个人信息返回200")
        resp = authed_client.request("GET", "/api/v1/me")
        assert resp.status_code == 200
        body = resp.json()
        assert body["code"] == 0
        assert body["data"]["username"] == "tester"
        assert body["data"]["role"] == "tester"


    @pytest.mark.negative
    def test_get_me_without_token_returns_401(self,raw_client):
        allure.dynamic.title("USER_002 - 未携带Token 获取个人信息返回401")
        resp = raw_client.request("GET","/api/v1/me")
        assert resp.status_code == 401
        assert resp.json()["code"] == 40101
