"""
backend/main.py
FastAPI Backend for Flutter Pet Marketplace
Complete with PostgreSQL, SQLAlchemy, and CORS for Flutter integration
"""

# ============ SECTION 1: IMPORTS ============
# Explanation: Import necessary libraries and modules

# FastAPI framework for building the API
from fastapi import FastAPI, HTTPException, status, Depends, Query, Path
# CORS middleware to allow Flutter frontend to communicate
from fastapi.middleware.cors import CORSMiddleware
# Pydantic for data validation and serialization
from pydantic import BaseModel, Field, validator
# Python standard library imports
from typing import Optional, List
from datetime import datetime
import uuid
import os
from dotenv import load_dotenv  # Load environment variables from .env file

# SQLAlchemy imports for database operations
from sqlalchemy import create_engine, Column, String, Integer, Float, Text, DateTime, Boolean
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker, Session
from sqlalchemy.sql import func  # SQL functions like NOW()

# Load environment variables from .env file in backend folder
load_dotenv()

# ============ SECTION 2: DATABASE CONFIGURATION ============
# Explanation: Setup PostgreSQL connection

# Get database URL from environment variable or use default for development
# Format: postgresql://username:password@host:port/database_name
DATABASE_URL = os.getenv(
    "DATABASE_URL",
    "postgresql://postgres:23376518@localhost:5432/petstore"  # Default for development
)

"""
DATABASE_URL EXPLANATION:
- postgresql:// → Protocol for PostgreSQL
- postgres → Username (default PostgreSQL user)
- password → Password you set during installation
- localhost → Database is on same machine
- 5432 → Default PostgreSQL port
- petstore → Name of our database
"""

# Create SQLAlchemy engine - manages database connections
engine = create_engine(
    DATABASE_URL,
    pool_size=10,        # Maximum 10 connections in pool
    max_overflow=20,     # Allow 20 extra connections if needed
    echo=False           # Set to True to see SQL queries in console (for debugging)
)

# Create session factory - produces database sessions
SessionLocal = sessionmaker(
    autocommit=False,    # We control when to commit
    autoflush=False,     # We control when to flush
    bind=engine          # Bind to our PostgreSQL engine
)

# Base class for all SQLAlchemy models
Base = declarative_base()

# ============ SECTION 3: DATABASE MODELS ============
# Explanation: Define database tables as Python classes

class Pet(Base):
    """
    SQLAlchemy model representing the 'pets' table in PostgreSQL.
    Each attribute = column in the database table.
    """
    __tablename__ = "pets"  # Actual table name in PostgreSQL
    
    # Primary key column - unique identifier for each pet
    id = Column(
        String,           # Data type: String (could use UUID but String is simpler)
        primary_key=True, # This is the primary key
        index=True,       # Create index for faster lookups
        default=lambda: str(uuid.uuid4())  # Auto-generate UUID
    )
    
    # Pet name column
    name = Column(
        String(100),      # VARCHAR(100) - max 100 characters
        nullable=False,   # NOT NULL - must have a value
        index=True        # Index for faster name searches
    )
    
    # Pet type column (dog, cat, etc.)
    type = Column(
        String(50),
        nullable=False,
        index=True        # Index since we often filter by type
    )
    
    # Breed column with default value
    breed = Column(
        String(100),
        default="Mixed"   # Default value if not specified
    )
    
    # Age in years
    age = Column(
        Integer,
        default=1,
        nullable=False
    )
    
    # Price in local currency
    price = Column(
        Float,            # Decimal number
        nullable=False,
        index=True        # Index for price range queries
    )
    
    # Description text
    description = Column(
        Text,             # Unlimited text length
        default=""        # Empty string by default
    )
    
    # Image URL for pet photo
    image_url = Column(
        String(500),      # URL can be up to 500 chars
        default=""
    )
    
    # Timestamp when pet was created
    created_at = Column(
        DateTime(timezone=True),  # Store with timezone
        server_default=func.now() # Default to current timestamp
    )
    
    # Timestamp when pet was last updated
    updated_at = Column(
        DateTime(timezone=True),
        server_default=func.now(),
        onupdate=func.now()  # Auto-update on modification
    )
    
    # Seller ID (would link to users table in real app)
    seller_id = Column(
        String(100),
        default="anonymous"
    )
    
    # Availability status
    is_available = Column(
        Boolean,          # True/False
        default=True,
        index=True        # Index for filtering available pets
    )
    
    def to_dict(self):
        """
        Convert SQLAlchemy object to Python dictionary.
        Makes it easy to return as JSON from API.
        """
        return {
            "id": self.id,
            "name": self.name,
            "type": self.type,
            "breed": self.breed,
            "age": self.age,
            "price": self.price,
            "description": self.description,
            "image_url": self.image_url,
            "created_at": self.created_at.isoformat() if self.created_at else None,
            "updated_at": self.updated_at.isoformat() if self.updated_at else None,
            "seller_id": self.seller_id,
            "is_available": self.is_available
        }

# Create all tables in PostgreSQL if they don't exist
Base.metadata.create_all(bind=engine)

# ============ SECTION 4: DATABASE DEPENDENCY ============
# Explanation: Provide database session to each API request

def get_db():
    """
    FastAPI dependency that provides a database session.
    Creates new session for each request and closes it afterwards.
    """
    db = SessionLocal()  # Create new database session
    try:
        yield db        # Give session to endpoint function
    finally:
        db.close()      # Always close session (important!)

# ============ SECTION 5: PYDANTIC SCHEMAS ============
# Explanation: Define data validation models for API

class PetCreate(BaseModel):
    """
    Schema for creating a new pet (input validation).
    Used when POST request sends data to create pet.
    """
    name: str = Field(
        ...,  # '...' means required field
        min_length=1,
        max_length=100,
        description="Pet's name"
    )
    
    type: str = Field(
        ...,
        pattern="^(dog|cat|bird|fish|rabbit|hamster)$",
        description="Type of pet"
    )
    
    breed: Optional[str] = Field(
        default="Mixed",
        max_length=100,
        description="Breed (optional)"
    )
    
    age: Optional[int] = Field(
        default=1,
        ge=0,  # Greater than or equal to 0
        le=30,  # Less than or equal to 30
        description="Age in years"
    )
    
    price: float = Field(
        ...,
        gt=0,  # Greater than 0
        le=10000,  # Less than or equal to 10000
        description="Price in USD"
    )
    
    description: Optional[str] = Field(
        default="",
        max_length=500,
        description="Description"
    )
    
    image_url: Optional[str] = Field(
        None,
        description="URL of pet image"
    )
    
    # Example JSON for API documentation
    class Config:
        schema_extra = {
            "example": {
                "name": "Max",
                "type": "dog",
                "breed": "Golden Retriever",
                "age": 2,
                "price": 299.99,
                "description": "Friendly and playful"
            }
        }

class PetResponse(BaseModel):
    """
    Schema for API responses when returning pet data.
    Defines what fields are included in API responses.
    """
    id: str
    name: str
    type: str
    breed: str
    age: int
    price: float
    description: str
    image_url: Optional[str]
    created_at: datetime
    seller_id: str
    is_available: bool
    
    # This allows converting SQLAlchemy objects to this schema
    class Config:
        from_attributes = True   # pydantic v2 (instead of orm_mode)

# ============ SECTION 6: FASTAPI APP INITIALIZATION ============
# Explanation: Create and configure the FastAPI application

# Create FastAPI application with metadata
app = FastAPI(
    title="Pet Marketplace API",
    description="Backend for Flutter Pet Marketplace App",
    version="1.0.0",
    docs_url="/docs",      # Swagger UI documentation
    redoc_url="/redoc",    # Alternative documentation
)

# ============ SECTION 7: CORS CONFIGURATION ============
# Explanation: Allow Flutter frontend to call this API

app.add_middleware(
    CORSMiddleware,
    # Allow these origins (frontend URLs) to access the API
    #allow_origins=[
    #    "http://localhost",      # Flutter web
    #    "http://localhost:8080", # Common Flutter web port
    #    "http://localhost:3000", # React dev server
    #    "http://localhost:5000", # Alternative port
        # Add your Flutter app's production URL here
    #]
    allow_origins=["*"],      # Allow all origins (for development only)
    allow_credentials=True,      # Allow cookies/session
    allow_methods=["*"],         # Allow all HTTP methods
    allow_headers=["*"],         # Allow all headers
)

# ============ SECTION 8: API ENDPOINTS ============
# Explanation: Define the API routes and their functionality

@app.get("/", tags=["Root"])
async def root():
    """
    Root endpoint - API welcome and health check.
    Returns basic information about the API.
    """
    return {
        "message": "Pet Marketplace API",
        "version": "1.0.0",
        "docs": "/docs",
        "frontend": "Flutter app in ../frontend folder"
    }

@app.get("/api/health", tags=["Health"])
async def health_check(db: Session = Depends(get_db)):
    """
    Health check endpoint.
    Verifies API and database are working.
    """
    try:
        # Try to query database
        pet_count = db.query(Pet).count()
        return {
            "status": "healthy",
            "database": "connected",
            "total_pets": pet_count,
            "timestamp": datetime.now().isoformat()
        }
    except Exception as e:
        raise HTTPException(
            status_code=500,
            detail=f"Database error: {str(e)}"
        )

@app.post("/api/pets", response_model=PetResponse, status_code=201, tags=["Pets"])
async def create_pet(
    pet: PetCreate,              # Validated input data
    db: Session = Depends(get_db)  # Database session
):
    """
    Create a new pet in the database.
    
    Parameters:
    - pet: PetCreate object with validated data
    
    Returns:
    - Created pet with generated ID and timestamps
    """
    try:
        # Create database object from validated input
        db_pet = Pet(
            name=pet.name,
            type=pet.type,
            breed=pet.breed,
            age=pet.age,
            price=pet.price,
            description=pet.description,
            image_url=pet.image_url or f"/images/{uuid.uuid4()}.jpg",
            seller_id="demo_user"  # In real app, get from authentication
        )
        
        # Add to database session
        db.add(db_pet)
        
        # Save changes to database
        db.commit()
        
        # Refresh to get database-generated values (like timestamps)
        db.refresh(db_pet)
        
        return db_pet
        
    except Exception as e:
        # Rollback if error occurs
        db.rollback()
        raise HTTPException(
            status_code=500,
            detail=f"Failed to create pet: {str(e)}"
        )

@app.get("/api/pets", response_model=List[PetResponse], tags=["Pets"])
async def get_pets(
    type: Optional[str] = Query(None, description="Filter by pet type"),
    min_price: Optional[float] = Query(None, ge=0, description="Minimum price"),
    max_price: Optional[float] = Query(None, ge=0, description="Maximum price"),
    available_only: bool = Query(True, description="Show only available pets"),
    limit: int = Query(20, ge=1, le=100, description="Results per page"),
    offset: int = Query(0, ge=0, description="Skip N results"),
    db: Session = Depends(get_db)
):
    """
    Get list of pets with filtering and pagination.
    
    Parameters:
    - type: Filter by dog, cat, etc.
    - min_price/max_price: Price range filter
    - available_only: Only show available pets
    - limit: Number of results per page
    - offset: Pagination offset
    
    Returns:
    - List of pets matching criteria
    """
    # Start with base query
    query = db.query(Pet)
    
    # Apply filters
    if type:
        query = query.filter(Pet.type == type)
    
    if min_price is not None:
        query = query.filter(Pet.price >= min_price)
    
    if max_price is not None:
        query = query.filter(Pet.price <= max_price)
    
    if available_only:
        query = query.filter(Pet.is_available == True)
    
    # Order by newest first
    query = query.order_by(Pet.created_at.desc())
    
    # Apply pagination
    query = query.offset(offset).limit(limit)
    

    # Execute query and return results
    return query.all()

@app.get("/api/pets/{pet_id}", response_model=PetResponse, tags=["Pets"])
async def get_pet_by_id(
    pet_id: str = Path(..., description="ID of the pet"),
    db: Session = Depends(get_db)
):
    """
    Get a specific pet by ID.
    
    Parameters:
    - pet_id: Unique identifier of the pet
    
    Returns:
    - Pet object if found
    
    Raises:
    - 404 error if pet not found
    """
    # Query database for pet with this ID
    pet = db.query(Pet).filter(Pet.id == pet_id).first()
    
    if not pet:
        raise HTTPException(
            status_code=404,
            detail=f"Pet with ID {pet_id} not found"
        )
    
    return pet

@app.put("/api/pets/{pet_id}", response_model=PetResponse, tags=["Pets"])
async def update_pet(
    pet_id: str,
    pet_update: PetCreate,
    db: Session = Depends(get_db)
):
    """
    Update an existing pet.
    
    Parameters:
    - pet_id: ID of pet to update
    - pet_update: New data for the pet
    
    Returns:
    - Updated pet object
    """
    # Find existing pet
    pet = db.query(Pet).filter(Pet.id == pet_id).first()
    
    if not pet:
        raise HTTPException(status_code=404, detail="Pet not found")
    
    try:
        # Update only provided fields
        update_data = pet_update.dict(exclude_unset=True)
        for field, value in update_data.items():
            setattr(pet, field, value)
        
        # Save changes
        db.commit()
        db.refresh(pet)
        
        return pet
        
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=500, detail=str(e))

@app.delete("/api/pets/{pet_id}", tags=["Pets"])
async def delete_pet(
    pet_id: str,
    db: Session = Depends(get_db)
):
    """
    Mark a pet as unavailable (soft delete).
    
    Parameters:
    - pet_id: ID of pet to delete
    
    Returns:
    - Success message
    """
    pet = db.query(Pet).filter(Pet.id == pet_id).first()
    
    if not pet:
        raise HTTPException(status_code=404, detail="Pet not found")
    
    # Soft delete - mark as unavailable
    pet.is_available = False
    db.commit()
    
    return {
        "message": "Pet marked as unavailable",
        "pet_id": pet_id,
        "pet_name": pet.name
    }

@app.get("/api/stats", tags=["Stats"])
async def get_stats(db: Session = Depends(get_db)):
    """
    Get database statistics.
    Useful for dashboard in Flutter app.
    """
    total_pets = db.query(Pet).count()
    available_pets = db.query(Pet).filter(Pet.is_available == True).count()
    
    # Get average price
    avg_price = db.query(func.avg(Pet.price)).scalar() or 0
    
    # Get pets by type
    type_counts = {}
    results = db.query(Pet.type, func.count(Pet.id)).group_by(Pet.type).all()
    for pet_type, count in results:
        type_counts[pet_type] = count
    
    return {
        "total_pets": total_pets,
        "available_pets": available_pets,
        "average_price": round(float(avg_price), 2),
        "pets_by_type": type_counts,
        "timestamp": datetime.now().isoformat()
    }

# ============ SECTION 9: DATABASE INITIALIZATION ============

@app.on_event("startup")
async def startup_event():
    """
    Runs when the API starts.
    Adds sample data if database is empty.
    """
    db = SessionLocal()
    try:
        # Check if database is empty
        if db.query(Pet).count() == 0:
            print("📦 Adding sample pets to database...")
            
            sample_pets = [
                Pet(
                    name="Buddy",
                    type="dog",
                    breed="Golden Retriever",
                    age=2,
                    price=299.99,
                    description="Friendly golden retriever",
                    image_url="https://images.dog.ceo/breeds/retriever-golden/n02099601_1003.jpg"
                ),
                Pet(
                    name="Luna",
                    type="cat",
                    breed="Siamese",
                    age=3,
                    price=199.99,
                    description="Elegant Siamese cat",
                    image_url="https://cdn2.thecatapi.com/images/9u1.jpg"
                ),
                Pet(
                    name="Charlie",
                    type="dog",
                    breed="Beagle",
                    age=1,
                    price=249.99,
                    description="Playful puppy",
                    image_url="https://images.dog.ceo/breeds/beagle/n02088364_161.jpg"
                ),
                Pet(
                    name="Milo",
                    type="cat",
                    breed="Maine Coon",
                    age=4,
                    price=299.99,
                    description="Large fluffy cat",
                    image_url="https://cdn2.thecatapi.com/images/8rq.jpg"
                ),
            ]
            
            db.add_all(sample_pets)
            db.commit()
            print(f"✅ Added {len(sample_pets)} sample pets")
        
        pet_count = db.query(Pet).count()
        print(f"🚀 API started successfully")
        print(f"📊 Database connected with {pet_count} pets")
        print(f"🌐 API running at: http://localhost:8000")
        print(f"📚 Documentation at: http://localhost:8000/docs")
        
    except Exception as e:
        print(f"❌ Startup error: {e}")
    finally:
        db.close()

# ============ SECTION 10: MAIN ENTRY POINT ============

if __name__ == "__main__":
    import uvicorn
    
    # Run the FastAPI application
    uvicorn.run(
        "main:app",           # Module:app instance
        host="0.0.0.0",       # Listen on all network interfaces
        port=8000,            # Default FastAPI port
        reload=True,          # Auto-reload on code changes
        log_level="info"      # Logging level
    )