"""Standardized backend response & error envelope."""
from __future__ import annotations

from typing import Any, Generic, Optional, TypeVar
from pydantic import BaseModel

T = TypeVar("T")


class ApiResponse(BaseModel, Generic[T]):
    success: bool
    data: Optional[T] = None
    error_code: Optional[str] = None
    error_message: Optional[str] = None
    metadata: dict[str, Any] = {}

    @classmethod
    def ok(cls, data: T, **metadata: Any) -> "ApiResponse[T]":
        return cls(success=True, data=data, metadata=metadata)

    @classmethod
    def fail(cls, code: str, message: str, **metadata: Any) -> "ApiResponse[Any]":
        return cls(success=False, error_code=code, error_message=message, metadata=metadata)
